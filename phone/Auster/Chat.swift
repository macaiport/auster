// The chat page's web view (docs/plans/phone-app.md, section 6): it answers to the one key, is kept to the one Mac by a
// content rule, and tells the model what became of each page.
import WebKit

let loadSeconds: TimeInterval = 10  // WebKit's own patience is 60

@MainActor
final class Chat: NSObject, WKNavigationDelegate {
  enum Event: Equatable { case up, pairing, refused, starting, failed(Failure) }

  // One store, one folder, which is left out of the device's backup. The identifier is the app's own and never changes.
  static let storeID = UUID(uuidString: "6B0C9E1D-5B2F-4B0E-9C57-2E1D3A7F4C86")!

  let web: WKWebView
  let store = WKWebsiteDataStore(forIdentifier: Chat.storeID)
  var on: (Event) -> Void = { _ in }
  private var mac: Mac?
  private var target: URL?
  private var keyRefused = false
  private var committed = false  // a page is here: what it asks for by itself fails without a word to the app
  private var turn = 0

  override init() {
    let c = WKWebViewConfiguration()
    c.websiteDataStore = store
    #if AUSTER_TEST
      TestWays.proxy(store)
    #endif
    web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 780), configuration: c)
    super.init()
    web.navigationDelegate = self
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
      load()
    }
  }

  func again() { if target != nil { load() } }

  private func load() {
    guard let target else { return }
    (keyRefused, committed) = (false, false)
    web.load(URLRequest(url: target, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: loadSeconds))
  }

  // Another Mac must never be sent the credential of the one before it. The cookie is the host's alone, for any port.
  func forgetCredential(_ host: String) async {
    for c in await store.httpCookieStore.allCookies() where c.name == "__Host-auster" && c.domain.lowercased() == host {
      await store.httpCookieStore.deleteCookie(c)
    }
  }

  // Once the page is up the app hears nothing of its requests, so it asks through the page, in a script world of its
  // own. whoami is the front door's own answer (401: this device is refused); /health is the engine's (502 or 503:
  // starting). 0 is no answer. nil when there is no page to ask through.
  func ask() async -> (whoami: Int, health: Int)? {
    let js = """
      const ask = async (path) => {
        const c = new AbortController(), t = setTimeout(() => c.abort(), 5000);
        try { return (await fetch(path, { cache: 'no-store', signal: c.signal })).status; }
        catch (e) { return 0; } finally { clearTimeout(t); }
      };
      return await Promise.all([ask('/auster/v1/whoami'), ask('/health')]);
      """
    guard let r = try? await web.callAsyncJavaScript(js, contentWorld: .defaultClient) as? [Int], r.count == 2
    else { return nil }
    return (r[0], r[1])
  }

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
    guard let u = action.request.url, let frame = action.targetFrame, !action.shouldPerformDownload else { return .cancel }
    if !frame.isMainFrame { return isMac(u) || ["about", "blob", "data"].contains(u.scheme ?? "") ? .allow : .cancel }
    guard isMac(u) else { return .cancel }
    if u.path() == "/" { target = mac?.home }  // paired: from here on the chat page is what is loaded again
    return .allow
  }

  func webView(_ w: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
    guard response.isForMainFrame else { return response.canShowMIMEType ? .allow : .cancel }
    switch (response.response as? HTTPURLResponse)?.statusCode {
    case 200 where response.canShowMIMEType: return .allow
    case 401: on(.refused)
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

  func webViewWebContentProcessDidTerminate(_ w: WKWebView) { again() }
}
