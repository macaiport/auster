// The first code's page (docs/plans/phone-app.md, section 6), in a web view of its own behind the camera. Its script
// asks the Mac by its name over HTTPS, the app accepts the Mac's key, and the Mac shows the second code. The page comes
// over plain HTTP and anyone on the network could replace it, so this view stores nothing, sees nothing of the chat's,
// opens no other page, and has no delegate for dialogs, windows or downloads.
import WebKit

@MainActor
final class First: NSObject, WKNavigationDelegate {
  let web: WKWebView
  var on: (Failure) -> Void = { _ in }
  private let page: URL
  private let fingerprint: String
  private var keyRefused = false
  private var closed = false

  init(_ url: URL, fingerprint: String) {
    (page, self.fingerprint) = (url, fingerprint)
    let c = WKWebViewConfiguration()
    c.websiteDataStore = .nonPersistent()
    c.mediaTypesRequiringUserActionForPlayback = .all
    #if AUSTER_TEST
      TestWays.proxy(c.websiteDataStore)
    #endif
    web = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 780), configuration: c)
    super.init()
    web.navigationDelegate = self
    load()
  }

  func close() {
    closed = true
    web.stopLoading()
    web.navigationDelegate = nil
    web.removeFromSuperview()
  }

  private func load() {
    keyRefused = false
    web.load(URLRequest(url: page, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: loadSeconds))
  }

  func webView(_ w: WKWebView, respondTo challenge: URLAuthenticationChallenge) async -> (
    URLSession.AuthChallengeDisposition, URLCredential?
  ) {
    let a = answer(challenge, fingerprint: fingerprint)
    if a.0 != .useCredential, !closed, !keyRefused {
      keyRefused = true
      on(.otherKey)
    }
    return a
  }

  func webView(_ w: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
    guard action.targetFrame?.isMainFrame == true, !action.shouldPerformDownload, let u = action.request.url,
      u.scheme == page.scheme, u.host() == page.host(), u.port == page.port, u.path() == page.path()
    else { return .cancel }
    return .allow
  }

  func webView(_ w: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
    guard (response.response as? HTTPURLResponse)?.statusCode == 200, response.canShowMIMEType else {
      again()
      return .cancel
    }
    return .allow
  }

  // The page tries again by itself only once it has loaded, so until then it is loaded again.
  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError error: Error) {
    guard let f = Failure(error, keyRefused: keyRefused) else { return }
    if f == .blocked { on(.blocked) } else { again() }
  }

  private func again() {
    Task {
      try? await Task.sleep(for: .seconds(5))
      if !closed { load() }
    }
  }
}
