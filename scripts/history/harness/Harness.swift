// The history plan's harness (docs/plans/history.md, section 3; docs/history.md): one web view of WebKit, on the Mac
// (HMMac) or in the simulator (HMPhone), driven through files so that a tool, and no person, runs the page.
//
// Its folder IO holds `config` (JSON: "store", the UUID of the web view's data store, kept by WebKit until it is
// removed; "url", loaded at start; "proxy", a CONNECT proxy's port on 127.0.0.1, as the phone app's tests lead the
// test Mac's name there (phone/net.pl); "pin", the sha256 of the test front door's certificate, the only one taken).
// The driver writes `cmd` by rename, a JSON object {"id", "op", ...}; the harness runs it, writes `res-<id>` by
// rename and removes `cmd`. Ops: `load` {url}; `reload`; `killweb`; `webpid`; `js` {body}, run as the body of an async
// function in the page's own world, whose return value is passed on as JSON; `hide` and `show` (the Mac: the window
// taken out and put back, as an app sent behind and brought to the front); `quit`. What the page posts to
// `webkit.messageHandlers.hm` is added to `IO/log`, a line each, after the seconds since the harness started, so
// that it outlives a load. Alerts and confirms go to the log too, a confirm answered yes.
import CryptoKit
import Network
import WebKit

@MainActor
final class Harness: NSObject, WKNavigationDelegate, WKScriptMessageHandler, WKUIDelegate {
  let io: URL
  let web: WKWebView
  private let started = Date()
  private var waiting: ((String?) -> Void)?
  private let pin: String?

  init(io: URL) {
    self.io = io
    let conf = (try? JSONSerialization.jsonObject(with: Data(contentsOf: io.appending(path: "config")))) as? [String: String] ?? [:]
    pin = conf["pin"]
    let c = WKWebViewConfiguration()
    let store = WKWebsiteDataStore(forIdentifier: UUID(uuidString: conf["store"] ?? "") ?? UUID())
    if let p = conf["proxy"], let port = NWEndpoint.Port(p) {
      store.proxyConfigurations = [ProxyConfiguration(httpCONNECTProxy: .hostPort(host: "127.0.0.1", port: port))]
    }
    c.websiteDataStore = store
    web = WKWebView(frame: CGRect(x: 0, y: 0, width: 1100, height: 900), configuration: c)
    super.init()
    c.userContentController.add(self, name: "hm")
    web.navigationDelegate = self
    web.uiDelegate = self
    if #available(macOS 13.3, iOS 16.4, *) { web.isInspectable = true }
    note("harness up, store \(conf["store"] ?? "-")")
    if let u = conf["url"], let url = URL(string: u) { web.load(URLRequest(url: url)) }
    Task { await loop() }
  }

  func note(_ s: String) {
    let line = String(format: "%.3f\t", Date().timeIntervalSince(started)) + s.replacingOccurrences(of: "\n", with: " ") + "\n"
    let f = io.appending(path: "log")
    if let h = try? FileHandle(forWritingTo: f) {
      h.seekToEndOfFile()
      h.write(Data(line.utf8))
      try? h.close()
    } else {
      try? Data(line.utf8).write(to: f)
    }
  }

  func userContentController(_ u: WKUserContentController, didReceive m: WKScriptMessage) {
    note("\(m.body)")
  }

  func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage s: String, initiatedByFrame f: WKFrameInfo) async {
    note("alert\t\(s)")
  }

  func webView(_ w: WKWebView, runJavaScriptConfirmPanelWithMessage s: String, initiatedByFrame f: WKFrameInfo) async -> Bool {
    note("confirm\t\(s)")
    return true
  }

  func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
    note("loaded\t\(w.url?.absoluteString ?? "")")
    waiting?(nil)
    waiting = nil
  }

  func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { failed(e) }
  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { failed(e) }
  private func failed(_ e: Error) {
    let ns = e as NSError
    note("failed\t\(ns.domain) \(ns.code)")
    waiting?("\(ns.domain) \(ns.code)")
    waiting = nil
  }

  func webView(_ w: WKWebView, respondTo challenge: URLAuthenticationChallenge) async -> (
    URLSession.AuthChallengeDisposition, URLCredential?
  ) {
    let space = challenge.protectionSpace
    guard space.authenticationMethod == NSURLAuthenticationMethodServerTrust, let trust = space.serverTrust,
      let leaf = (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first, let pin,
      SHA256.hash(data: SecCertificateCopyData(leaf) as Data).map({ String(format: "%02x", $0) }).joined() == pin
    else {
      note("certificate refused")
      return (.rejectProtectionSpace, nil)
    }
    return (.useCredential, URLCredential(trust: trust))
  }

  // As the phone app does (phone/Auster/Chat.swift, webViewWebContentProcessDidTerminate and load()): the page loaded
  // again, from the Mac and not from the local cache.
  func webViewWebContentProcessDidTerminate(_ w: WKWebView) {
    note("web content process ended")
    if let u = w.url { w.load(URLRequest(url: u, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)) }
  }

  private func navigate(_ start: () -> Void) async -> String? {
    await withCheckedContinuation { k in
      waiting = { k.resume(returning: $0) }
      start()
    }
  }

  private func run(_ cmd: [String: Any]) async -> [String: Any] {
    switch cmd["op"] as? String {
    case "load":
      guard let u = cmd["url"] as? String, let url = URL(string: u) else { return ["error": "no url"] }
      let e = await navigate { web.load(URLRequest(url: url)) }
      return e == nil ? ["ok": true] : ["error": e!]
    case "reload":
      let e = await navigate { web.reload() }
      return e == nil ? ["ok": true] : ["error": e!]
    case "js":
      do {
        let v = try await web.callAsyncJavaScript(cmd["body"] as? String ?? "", contentWorld: .page)
        if let v, JSONSerialization.isValidJSONObject([v]) { return ["ok": true, "value": v] }
        return ["ok": true, "value": v.map { "\($0)" } ?? NSNull()]
      } catch {
        return ["error": "\(error)"]
      }
    case "hide", "show":
      Shell.shown(cmd["op"] as? String == "show")
      note(cmd["op"] as! String)
      return ["ok": true]
    case "killweb":  // WebKit's own test hook: the page's web process ended, as iOS ends one in the background
      web.perform(NSSelectorFromString("_killWebContentProcess"))
      note("killweb")
      return ["ok": true]
    case "webpid":  // the page's web process, for ending it from outside while the app is behind
      return ["ok": true, "value": (web.value(forKey: "_webProcessIdentifier") as? Int) ?? 0]
    case "quit":
      note("quit")
      exit(0)
    default:
      return ["error": "unknown op"]
    }
  }

  private func loop() async {
    let fm = FileManager.default
    let cmdFile = io.appending(path: "cmd")
    while true {
      if let d = try? Data(contentsOf: cmdFile), let cmd = try? JSONSerialization.jsonObject(with: d) as? [String: Any] {
        try? fm.removeItem(at: cmdFile)
        let id = cmd["id"] as? Int ?? 0
        let res = await run(cmd)
        let out = (try? JSONSerialization.data(withJSONObject: res)) ?? Data("{\"error\":\"not JSON\"}".utf8)
        let t = io.appending(path: "res-\(id).t")
        try? out.write(to: t)
        rename(t.path, io.appending(path: "res-\(id)").path)
      }
      try? await Task.sleep(for: .milliseconds(50))
    }
  }
}
