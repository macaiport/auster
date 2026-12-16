// The chat page's web view (docs/plans/phone-app.md, section 6): it answers to the one key, is kept to the one Mac by a
// content rule, and tells the model what became of each page. What the page leaves to a browser is passed on too: its
// alerts, the links in an answer, and the files it exports. It calls neither confirm nor prompt (b12359).
import WebKit

let loadSeconds: TimeInterval = 10  // WebKit's own patience is 60

@MainActor
final class Chat: NSObject, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
  enum Event: Equatable { case up, pairing, refused, starting, busy, failed(Failure) }
  struct Answers { var whoami = 0, name: String?, health = 0, busy = false }

  // One store, one folder, which is left out of the device's backup. The identifier is the app's own and never changes.
  static let storeID = UUID(uuidString: "6B0C9E1D-5B2F-4B0E-9C57-2E1D3A7F4C86")!

  let web: WKWebView
  let store = WKWebsiteDataStore(forIdentifier: Chat.storeID)
  var on: (Event) -> Void = { _ in }
  var alert: (String) async -> Void = { _ in }
  var link: (URL) -> Void = { _ in }
  var exported: (URL) -> Void = { _ in }
  static let exports = URL.temporaryDirectory.appending(path: "exports")
  private var mac: Mac?
  private var target: URL?
  private var keyRefused = false
  private var committed = false  // a page is here: what it asks for by itself fails without a word to the app
  private var turn = 0

  // A web view made before UIApplication is there looks right and ends the app at the first touch.
  override init() {
    let c = WKWebViewConfiguration()
    c.websiteDataStore = store
    #if AUSTER_TEST
      TestWays.appRuns()
      TestWays.proxy(store)
    #endif
    web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 780), configuration: c)
    super.init()
    web.navigationDelegate = self
    web.uiDelegate = self
  }

  // Everything is blocked but the Mac's own address. With no rule nothing is loaded.
  private static func rule(_ m: Mac) -> String {
    let at = m.host.replacingOccurrences(of: ".", with: #"\\."#) + ":\(m.port)/"
    let pass = ["^https://\(at)", "^wss://\(at)", "^blob:https://\(at)"].map {
      #"{"trigger":{"url-filter":"\#($0)","url-filter-is-case-sensitive":true},"action":{"type":"ignore-previous-rules"}}"#
    }
    return
      #"[{"trigger":{"url-filter":".*"},"action":{"type":"block"}},\#(pass.joined(separator: ",")),"#
      + #"{"trigger":{"url-filter":"^data:"},"action":{"type":"ignore-previous-rules"}}]"#
  }

  func open(_ m: Mac, _ url: URL) {
    (mac, target) = (m, url)
    turn += 1
    let mine = turn
    web.stopLoading()
    Task {
      let list = try? await WKContentRuleListStore.default().compileContentRuleList(
        forIdentifier: "mac", encodedContentRuleList: Chat.rule(m))
      guard mine == turn else { return }
      guard let list else { return on(.failed(.unreachable)) }
      web.configuration.userContentController.removeAllContentRuleLists()
      web.configuration.userContentController.add(list)
      load(url)
    }
  }

  // The chat page is loaded again where it was, at the conversation that was open; anything else as it was first loaded.
  func again() {
    guard let target else { return }
    if target == mac?.home, let u = web.url, isMac(u), u.path() == "/" { load(u) } else { load(target) }
  }

  private func load(_ url: URL) {
    (keyRefused, committed) = (false, false)
    web.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: loadSeconds))
  }

  // An answer cut short in the conversation that is open. The page keeps how far it got under this key until the answer
  // is whole or stopped, writing it at most each 500 ms while bytes come (b12359). Back from a suspension it asks the Mac
  // for the rest once, and gives up if that fails; loaded again at the conversation, it picks the answer up. Cut short:
  // not written for 15 s, or not since just after the app came back (asked 4 s after). Never while something is typed,
  // which the page keeps in memory only.
  func cutShort(since back: Date) async -> Bool {
    let js = #"""
      const m = /^#\/chat\/([^/?#]+)/.exec(location.hash);
      if (!m || [...document.querySelectorAll('textarea')].some((t) => t.value.trim())) return false;
      try {
        const at = JSON.parse(localStorage.getItem('LlamaUi.streamResume.' + decodeURIComponent(m[1]))).updatedAt;
        return Date.now() - at > 15000 || at < back + 1500;
      } catch (e) { return false; }
      """#
    let a: [String: Any] = ["back": back.timeIntervalSince1970 * 1000]
    return (try? await web.callAsyncJavaScript(js, arguments: a, contentWorld: .defaultClient) as? Bool) ?? false
  }

  // Another Mac must never be sent the credential of the one before it. The cookie is the host's alone, for any port.
  func forgetCredential(_ host: String) async {
    for c in await store.httpCookieStore.allCookies() where c.name == "__Host-auster" && c.domain.lowercased() == host {
      await store.httpCookieStore.deleteCookie(c)
    }
  }

  // Once the page is up the app hears nothing of its requests, so it asks through the page, in a script world of its
  // own. whoami is the front door's own answer (401: this device is refused), with the Mac's name; /health is the
  // engine's (502 or 503: starting, or busy when the header says so: docs/plans/give-way.md, section 6). 0 is no answer.
  // nil when there is no page to ask through.
  func ask() async -> Answers? {
    let js = """
      const ask = async (path) => {
        const c = new AbortController(), t = setTimeout(() => c.abort(), 5000);
        try {
          const r = await fetch(path, { cache: 'no-store', signal: c.signal });
          const name = path !== '/health' && r.status === 200 ? (await r.json()).mac : null;
          return { status: r.status, reason: r.headers.get('Auster-Reason') ?? '', name: typeof name === 'string' ? name : '' };
        } catch (e) { return { status: 0 }; } finally { clearTimeout(t); }
      };
      return await Promise.all([ask('/auster/v1/whoami'), ask('/health')]);
      """
    guard let r = try? await web.callAsyncJavaScript(js, contentWorld: .defaultClient) as? [[String: Any]], r.count == 2
    else { return nil }
    let name = r[0]["name"] as? String ?? ""
    return Answers(
      whoami: r[0]["status"] as? Int ?? 0, name: name.isEmpty ? nil : name, health: r[1]["status"] as? Int ?? 0,
      busy: r[1]["reason"] as? String == Chat.noRoom)
  }

  static let noRoom = "no_room"  // Auster-Reason, beside a 503: another program holds the Mac's memory (docs/api.md)

  private func isMac(_ u: URL) -> Bool {
    guard let mac else { return false }
    return u.scheme == "https" && u.host()?.lowercased() == mac.host && u.port == mac.port
  }

  func webView(_ w: WKWebView, respondTo challenge: URLAuthenticationChallenge) async -> (
    URLSession.AuthChallengeDisposition, URLCredential?
  ) {
    let a = answer(challenge, fingerprint: mac?.fingerprint)
    if a.0 != .useCredential, !keyRefused {
      keyRefused = true
      if committed { on(.failed(.otherKey)) }
    }
    return a
  }

  func webView(_ w: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
    guard let u = action.request.url else { return .cancel }
    let scheme = u.scheme ?? ""
    if action.shouldPerformDownload { return isMac(u) || ["blob", "data"].contains(scheme) ? .download : .cancel }
    if let frame = action.targetFrame, !frame.isMainFrame {
      return isMac(u) || ["about", "blob", "data"].contains(scheme) ? .allow : .cancel
    }
    guard isMac(u) else {
      // Only what opens a new window, as the page's links do: WebKit lets that through on a tap alone, a plain link on a script's click too.
      if action.targetFrame == nil, action.sourceFrame.isMainFrame, ["http", "https"].contains(scheme) { link(u) }
      return .cancel
    }
    if action.targetFrame != nil, u.path() == "/" { target = mac?.home }  // paired: from here on the chat page is what is loaded again
    return .allow
  }

  func webView(_ w: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
    guard response.isForMainFrame else { return response.canShowMIMEType ? .allow : .cancel }
    let http = response.response as? HTTPURLResponse
    switch http?.statusCode {
    case 200 where response.canShowMIMEType: return .allow
    case 401: on(.refused)
    case 503 where http?.value(forHTTPHeaderField: "Auster-Reason") == Chat.noRoom: on(.busy)
    case 502, 503: on(.starting)
    default: on(.failed(.unreachable))
    }
    return .cancel
  }

  // The pairing page is a 200 too: the Mac counts as paired once its chat page is here.
  func webView(_ w: WKWebView, didCommit n: WKNavigation!) {
    guard let u = w.url, isMac(u) else { return }
    committed = true
    on(u.path() == "/pair" ? .pairing : .up)
  }

  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError error: Error) {
    if let f = Failure(error, keyRefused: keyRefused) { on(.failed(f)) }
  }

  // Cut off halfway through the page.
  func webView(_ w: WKWebView, didFail n: WKNavigation!, withError error: Error) {
    if let f = Failure(error, keyRefused: keyRefused) { on(.failed(f)) }
  }

  // The page's "Open in new tab": there are no tabs, so what is the Mac's opens here.
  func webView(
    _ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures f: WKWindowFeatures
  ) -> WKWebView? {
    if let u = a.request.url, isMac(u) { w.load(a.request) }
    return nil
  }

  func webViewWebContentProcessDidTerminate(_ w: WKWebView) { again() }

  func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame f: WKFrameInfo) async {
    await alert(message)
  }

  // An export: into a folder of its own, deleted once it has been handed on.
  func webView(_ w: WKWebView, navigationAction a: WKNavigationAction, didBecome d: WKDownload) { d.delegate = self }

  func download(_ d: WKDownload, decideDestinationUsing r: URLResponse, suggestedFilename name: String) async -> URL? {
    let folder = Chat.exports.appending(path: UUID().uuidString)
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder.appending(path: name.replacingOccurrences(of: "/", with: "_"))
  }

  func downloadDidFinish(_ d: WKDownload) { if let f = d.progress.fileURL { exported(f) } }
}
