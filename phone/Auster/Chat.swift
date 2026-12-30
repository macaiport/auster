// The chat page's web view (docs/plans/phone-app.md, section 6): it answers to the one key, is kept to the one Mac by a
// content rule, and tells the model what became of each page. What the page leaves to a browser is passed on too: its
// alerts, the links in an answer, and the files it exports. It calls neither confirm nor prompt (b12359).
import WebKit

let loadSeconds: TimeInterval = 10  // WebKit's own patience is 60
let lingerSeconds: TimeInterval = 15  // iOS gives an app put down about 30

@MainActor
final class Chat: NSObject, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
  enum Event: Equatable { case up, pairing, refused, starting, busy, failed(Failure) }
  // What whoami says of this device, as the Mac sent it: shown as it is, never as Markdown. Status 0 is no answer.
  struct Who: Equatable { var status = 0, account = "", device = "", kind = "", mac: String? }
  struct Answers { var who = Who(), health = 0, busy = false }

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
  private var left: (() -> Void)?  // what waits for the page of another Mac to be gone
  private var lingering = UIBackgroundTaskIdentifier.invalid

  // A web view made before UIApplication is there looks right and ends the app at the first touch.
  override init() {
    let c = WKWebViewConfiguration()
    c.websiteDataStore = store
    c.userContentController.addUserScript(
      WKUserScript(source: Chat.darkFirst, injectionTime: .atDocumentStart, forMainFrameOnly: true, in: .defaultClient))
    #if AUSTER_TEST
      TestWays.appRuns()
      TestWays.proxy(store)
    #endif
    web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 780), configuration: c)
    // Where a page has painted nothing, the device's own background shows, dark or light, in place of WebKit's white.
    web.isOpaque = false
    web.backgroundColor = .systemBackground
    super.init()
    web.navigationDelegate = self
    web.uiDelegate = self
  }

  // The engine's page paints light until its own code has run, and only then turns dark: a white flash at each load on
  // a device set to dark. This marks the page dark before anything is painted, by the rule its code then applies itself
  // (b12359: the class `dark` on the document, unless the page's own setting, kept under `mode-watcher-mode`, says light).
  // A page that knows no such class is left as it is.
  static let darkFirst = """
    try {
      const m = localStorage.getItem('mode-watcher-mode');
      if (m === 'dark' || (m !== 'light' && matchMedia('(prefers-color-scheme: dark)').matches))
        document.documentElement.classList.add('dark');
    } catch (e) {}
    """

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
    (mac, target, left) = (m, url, nil)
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

  // Put down with the chat up: as it is hidden the page sends the Mac what it has not yet sent, and iOS stops a page
  // behind before that is done (docs/plans/history.md, section 10). A background task keeps the app running, and a call
  // into the page that has not yet come back keeps WebKit's own processes running with it, the page's store among
  // them: until `lingerSeconds` have passed, iOS says the time is up, or the app is in front again.
  func linger() {
    guard lingering == .invalid else { return }
    let mine = UIApplication.shared.beginBackgroundTask(withName: "sending on leaving") { [weak self] in self?.back() }
    guard mine != .invalid else { return }
    lingering = mine
    let over = { [weak self] in if self?.lingering == mine { self?.back() } }
    Task {
      _ = try? await web.callAsyncJavaScript(
        "await new Promise((r) => { globalThis.austerBack = r; });", arguments: [:], contentWorld: .defaultClient)
      over()  // the page went, or its process
    }
    Task {
      try? await Task.sleep(for: .seconds(lingerSeconds))
      over()
    }
  }

  func back() {
    guard lingering != .invalid else { return }
    web.evaluateJavaScript("globalThis.austerBack?.()", in: nil, in: .defaultClient)  // the call above comes back
    UIApplication.shared.endBackgroundTask(lingering)
    lingering = .invalid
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

  // Another Mac must never be sent the credential of the one before it, nor may its conversations stay here unseen. The
  // page is left first, since one still open would write again what is removed under it; then everything the store holds
  // goes, for every Mac there was, the credentials with it.
  func forget(_ then: @escaping @MainActor () -> Void) {
    (committed, target) = (false, nil)
    turn += 1
    left = { [store] in
      Task {
        await store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast)
        then()
      }
    }
    web.stopLoading()
    web.loadHTMLString("", baseURL: nil)
  }

  private func gone() {
    left?()
    left = nil
  }

  // Once the page is up the app hears nothing of its requests, so it asks through the page, in a script world of its
  // own. whoami is the front door's own answer (401: this device is refused), with the Mac's name; /health is the
  // engine's (502 or 503: starting, or busy when the header says so: docs/plans/give-way.md, section 6). 0 is no answer.
  // nil when there is no page to ask through.
  func ask() async -> Answers? {
    guard let r = await get(["/auster/v1/whoami", "/health"]) else { return nil }
    return Answers(
      who: who(r[0]), health: r[1]["status"] as? Int ?? 0, busy: r[1]["reason"] as? String == Chat.noRoom)
  }

  // For the profile, each time Settings opens. No page and no answer are the same to it.
  func whoami() async -> Who {
    #if AUSTER_TEST
      if let a = TestWays.answer("whoami") { return who(["status": 200, "body": a]) }
    #endif
    return who(await get(["/auster/v1/whoami"])?[0] ?? [:])
  }

  private func who(_ r: [String: Any]) -> Who {
    let body = r["body"] as? [String: Any]
    func label(_ of: String, _ key: String = "label") -> String { (body?[of] as? [String: Any])?[key] as? String ?? "" }
    let mac = body?["mac"] as? String ?? ""
    return Who(
      status: r["status"] as? Int ?? 0, account: label("account"), device: label("device"), kind: label("device", "kind"),
      mac: mac.isEmpty ? nil : mac)
  }

  private func get(_ paths: [String]) async -> [[String: Any]]? {
    let js = """
      const ask = async (path) => {
        const c = new AbortController(), t = setTimeout(() => c.abort(), 5000);
        try {
          const r = await fetch(path, { cache: 'no-store', signal: c.signal });
          const body = path !== '/health' && r.status === 200 ? await r.json() : null;
          return { status: r.status, reason: r.headers.get('Auster-Reason') ?? '', body };
        } catch (e) { return { status: 0 }; } finally { clearTimeout(t); }
      };
      return await Promise.all(paths.map(ask));
      """
    let r = try? await web.callAsyncJavaScript(js, arguments: ["paths": paths], contentWorld: .defaultClient)
    guard let r = r as? [[String: Any]], r.count == paths.count else { return nil }
    return r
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
    if left != nil { return scheme == "about" && action.targetFrame?.isMainFrame == true ? .allow : .cancel }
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
    guard left == nil else { return .cancel }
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
    guard let u = w.url, isMac(u) else { return gone() }
    guard left == nil else { return }
    committed = true
    on(u.path() == "/pair" ? .pairing : .up)
  }

  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError error: Error) {
    if let f = Failure(error, keyRefused: keyRefused) { left == nil ? on(.failed(f)) : gone() }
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

  func webViewWebContentProcessDidTerminate(_ w: WKWebView) { left == nil ? again() : gone() }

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
