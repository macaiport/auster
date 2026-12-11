// HMPhone: the harness (Harness.swift) as a simulator app, its web view the whole screen; IO is Documents/hm. Like the
// phone app's web view (phone/Auster/Chat.swift), its store is one kept by identifier, with no app-bound domains.
import SwiftUI
import WebKit

@MainActor
enum Shell { static func shown(_ on: Bool) {} }

struct WebView: UIViewRepresentable {
  let web: WKWebView
  func makeUIView(context: Context) -> WKWebView { web }
  func updateUIView(_ v: WKWebView, context: Context) {}
}

@main
struct HMPhone: App {
  let harness: Harness = {
    let io = URL.documentsDirectory.appending(path: "hm")
    try? FileManager.default.createDirectory(at: io, withIntermediateDirectories: true)
    return Harness(io: io)
  }()
  var body: some Scene { WindowGroup { WebView(web: harness.web).ignoresSafeArea() } }
}
