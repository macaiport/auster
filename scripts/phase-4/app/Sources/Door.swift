// Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M9): what the throwaway app does with the two codes
// of `auster pair`, shared by the iPhone app (Phone.swift) and the Mac harness (../Mac/Mac.swift). It makes no network
// request of its own: both links are loaded in the web view, whose pages do the rest, and the one thing the app adds is
// its answer to the certificate: the Mac's key, by the fingerprint the codes carry, and no other.
import CryptoKit
import Foundation
import Security
import WebKit

struct Code: Equatable {
  enum Kind: String { case trust, pair }
  let kind: Kind
  let url: URL
  let fingerprint: String

  init?(_ s: String) {  // docs/api.md, sections 3 and 4
    if let m = s.wholeMatch(of: #/http:\/\/[0-9.]{7,15}:[0-9]{4,5}\/start#[A-Za-z0-9_-]{11}\.([A-Za-z0-9_-]{43})/#) {
      (kind, fingerprint) = (.trust, String(m.1))
    } else if let m = s.wholeMatch(of: #/https:\/\/[A-Za-z0-9-]{1,63}\.local:[0-9]{4,5}\/pair#[0-9a-f]{32}\.([A-Za-z0-9_-]{43})/#) {
      (kind, fingerprint) = (.pair, String(m.1))
    } else {
      return nil
    }
    guard let u = URL(string: s) else { return nil }
    url = u
  }
}

// The base64url SHA-256 of the certificate's public key as its DER SubjectPublicKeyInfo, for a P-256 key, the only kind
// the front door has: Security gives the bare point, so the fixed 26 bytes in front of it are put back.
func keyFingerprint(_ certificate: SecCertificate) -> String? {
  guard let key = SecCertificateCopyKey(certificate),
    let point = SecKeyCopyExternalRepresentation(key, nil) as Data?, point.count == 65, point.first == 4
  else { return nil }
  let header: [UInt8] = [
    0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce,
    0x3d, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00,
  ]
  return Data(SHA256.hash(data: Data(header) + point)).base64EncodedString()
    .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
    .replacingOccurrences(of: "=", with: "")
}

@MainActor
final class Door: NSObject, WKNavigationDelegate {
  let web: WKWebView
  var fingerprint: String?
  var home: URL?  // https://<name>.local:<https port>/, once the pairing code is read
  var log: (String) -> Void = { _ in }
  var onTrusted: () -> Void = {}
  var onPaired: () -> Void = {}
  var onFailed: (String) -> Void = { _ in }
  private(set) var accepted = 0
  private(set) var refused = 0
  private(set) var lastError = 0  // NSURLErrorDomain's code for the last page that did not load
  var retries = 60  // a page that cannot reach the Mac is tried again each second: iOS may be asking the person meanwhile
  private var trustedSeen = false
  private var page: URL?

  init(store: WKWebsiteDataStore) {
    let c = WKWebViewConfiguration()
    c.websiteDataStore = store
    web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 780), configuration: c)
    super.init()
    web.navigationDelegate = self
  }

  func open(_ code: Code) {
    if let f = fingerprint, f != code.fingerprint {
      log("\(code.kind.rawValue) code refused: another key than the first code's")
      onFailed("This code is from another Mac.")
      return
    }
    fingerprint = code.fingerprint
    if code.kind == .pair { home = URL(string: "/", relativeTo: code.url)?.absoluteURL }
    log("\(code.kind.rawValue) code read")
    load(code.url)
    if code.kind == .trust { watchTrust() }
  }

  func openHome(_ url: URL, fingerprint f: String) {
    (home, fingerprint) = (url, f)
    load(url)
  }

  private func load(_ url: URL) {
    page = url
    web.load(URLRequest(url: url))
  }

  // The trust page's own script says when its probe of /trusted has loaded.
  private func watchTrust() {
    guard !trustedSeen else { return }
    web.evaluateJavaScript("(e => !!e && !e.hidden)(document.getElementById('s-trusted'))") { [weak self] v, _ in
      guard let self, !self.trustedSeen else { return }
      if v as? Bool == true {
        self.trustedSeen = true
        self.log("the trust page says this device trusts the Mac")
        self.onTrusted()
      } else {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self.watchTrust() }
      }
    }
  }

  // The device's record, and a streamed answer timed as the page itself would read it.
  func check(_ done: @escaping (String) -> Void) {
    let js = """
      const who = await (await fetch('/auster/v1/whoami')).json();
      const t0 = performance.now(), at = [], dec = new TextDecoder();
      const r = await fetch('/v1/chat/completions', { method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ messages: [{ role: 'user', content: 'Count from one to ten, in words.' }],
          stream: true, max_tokens: 40 }) });
      const rd = r.body.getReader();
      let text = '';
      for (;;) { const { done, value } = await rd.read(); if (done) break;
        at.push(Math.round(performance.now() - t0)); text += dec.decode(value, { stream: true }); }
      return JSON.stringify({ kind: who.device && who.device.kind, status: r.status, reads: at.length,
        events: (text.match(/^data: \\{/gm) || []).length, firstMs: at[0], lastMs: at[at.length - 1] });
      """
    web.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { r in
      switch r {
      case .success(let v): done("\(v)")
      case .failure(let e): done("failed: \(e.localizedDescription)")
      }
    }
  }

  func webView(
    _ webView: WKWebView, didReceive challenge: URLAuthenticationChallenge,
    completionHandler: @escaping @MainActor (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
  ) {
    let space = challenge.protectionSpace
    guard space.authenticationMethod == NSURLAuthenticationMethodServerTrust, let trust = space.serverTrust,
      let leaf = (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first
    else {
      completionHandler(.cancelAuthenticationChallenge, nil)
      return
    }
    if let want = fingerprint, keyFingerprint(leaf) == want {
      accepted += 1
      if accepted == 1 { log("the Mac's key accepted by its fingerprint") }
      completionHandler(.useCredential, URLCredential(trust: trust))
    } else {
      refused += 1
      log("a key refused: not the one the code names")
      completionHandler(.cancelAuthenticationChallenge, nil)
    }
  }

  // Only the trust page and the Mac's own HTTPS address are ever shown.
  func webView(
    _ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
    decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void
  ) {
    guard let u = action.request.url else { return decisionHandler(.cancel) }
    let ok = u.path == "/start" || (u.scheme == "https" && u.host == home?.host && u.port == home?.port)
      || ["about", "blob"].contains(u.scheme ?? "")
    if !ok { log("a page elsewhere was not opened") }
    decisionHandler(ok ? .allow : .cancel)
  }

  func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse,
    decisionHandler: @escaping @MainActor (WKNavigationResponsePolicy) -> Void
  ) {
    if response.isForMainFrame, let r = response.response as? HTTPURLResponse, r.statusCode >= 400 {
      log("the page answered \(r.statusCode)")
      onFailed("The Mac answered \(r.statusCode).")
    }
    decisionHandler(.allow)
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    guard let u = webView.url, let h = home, u.scheme == "https", u.host == h.host, u.path == "/" else { return }
    log("the chat page loaded")
    onPaired()
  }

  func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
    let e = error as NSError
    if e.code == NSURLErrorCancelled && refused == 0 { return }  // the next code's page took this one's place
    lastError = e.domain == NSURLErrorDomain ? e.code : 0
    log("a page did not load: \(e.domain) \(e.code)")
    onFailed(e.localizedDescription)
    let unreached = [NSURLErrorTimedOut, NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost,
      NSURLErrorDNSLookupFailed, NSURLErrorNotConnectedToInternet]
    guard unreached.contains(lastError), retries > 0, let p = page else { return }
    retries -= 1
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { if self.page == p { self.web.load(URLRequest(url: p)) } }
  }
}
