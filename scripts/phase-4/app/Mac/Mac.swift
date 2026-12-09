// Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M9): the throwaway app's shared half (Door.swift) run on
// the Mac, in a window off the screen, with no camera: a tool tries what the phone will do before the phone does it.
// Built and run by m9.sh, through `open`, as an app of its own, so that App Transport Security reads its Info.plist and
// macOS's question about the local network names it. `open` drops the exit status, so the last line says it.
//
//   pair <trust link> <file>     the trust link; then the link that m9.sh writes to <file> once `auster pair` draws the
//                                pairing code; then the device's record and a streamed answer. Its cookie is kept.
//   again <home> <fingerprint>   a new process: the chat page straight away, by the kept cookie; then the same check
//   refused <home> <fingerprint> the chat page with this fingerprint, or - for no pin at all, so that the system decides:
//                                0 when it does not load because of the certificate, and for no other reason. In a
//                                web view that has stored nothing
//   cached <home> <fingerprint>  the same with what `pair` stored: the chat page's service worker may show its own copy,
//                                so this asks the Mac through it: 0 when a key was refused and nothing was answered
//   ask <home> <fingerprint>     stays up for three minutes, trying the Mac each second, so that macOS's question about the
//                                local network can be answered: 0 once the Mac is reached
//   forget                       the kept cookie and everything else the web view stored, deleted
import AppKit
import WebKit

func end(_ n: Int32) -> Never {
  print("exit \(n)")
  exit(n)
}

@main
@MainActor
enum Mac {
  static var door: Door!
  static func main() {
    let a = CommandLine.arguments, app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let id = UUID(uuidString: "6D390000-0000-4000-8000-000000000009")!
    let t0 = Date()
    func say(_ s: String) { print(String(format: "%6.2f s  %@", Date().timeIntervalSince(t0), s)); fflush(stdout) }
    if a.count == 2, a[1] == "forget" {
      WKWebsiteDataStore.remove(forIdentifier: id) { e in
        say(e.map { "not deleted: \($0.localizedDescription)" } ?? "the web view's data deleted")
        end(e == nil ? 0 : 1)
      }
      app.run()
    }
    guard a.count == 4 else { say("usage"); end(2) }
    door = Door(store: a[1] == "refused" ? .nonPersistent() : WKWebsiteDataStore(forIdentifier: id))
    door.log = say
    door.retries = 0
    door.onFailed = { _ in DispatchQueue.main.async { say("not reached, so nothing is shown either way"); end(3) } }
    let w = NSWindow(contentRect: NSRect(x: -3000, y: -3000, width: 390, height: 780), styleMask: .borderless,
      backing: .buffered, defer: false)
    w.contentView = door.web
    w.orderBack(nil)
    func finish(_ s: String) {
      say("keys accepted \(door.accepted), refused \(door.refused)")
      say(s)
      end(s.contains("\"status\":200") ? 0 : 1)
    }
    var started = false
    door.onPaired = {
      guard !started else { return }
      started = true
      if a[1] == "refused" { say("LOADED"); end(1) }
      guard a[1] == "cached" else { return door.check(finish) }
      door.web.evaluateJavaScript("!!(navigator.serviceWorker && navigator.serviceWorker.controller)") { v, _ in
        say("shown by the page's service worker: \(v as? Bool == true ? "yes" : "no")")
        door.check { s in
          say(s)
          say("keys accepted \(door.accepted), refused \(door.refused)")
          end(door.accepted == 0 && door.refused > 0 && !s.contains("\"status\"") ? 0 : 1)
        }
      }
    }
    switch a[1] {
    case "pair":
      guard let c = Code(a[2]), c.kind == .trust else { say("not a trust code"); end(2) }
      door.onTrusted = { wait(a[3]) }
      door.open(c)
    case "again", "refused", "cached":
      if a[1] == "refused" {
        door.onFailed = { _ in
          DispatchQueue.main.async {  // Door has logged the error and counted the key by then
            say(door.refused > 0 ? "refused for its key, as it should be" : "not reached, so nothing is shown either way")
            end(door.refused > 0 ? 0 : 3)
          }
        }
      }
      if a[3] == "-" {
        door.home = URL(string: a[2])
        door.web.navigationDelegate = Bare.shared
        Bare.shared.ended = { e in  // NSURLErrorSecureConnectionFailed (-1200) to NSURLErrorServerCertificateNotYetValid
          if e == 0 { say("LOADED"); end(1) }
          let cert = (-1204 ... -1200).contains(e)
          say(cert ? "refused by the system for its certificate (\(e)), as it should be" : "not reached (\(e)), so nothing is shown either way")
          end(cert ? 0 : 3)
        }
        door.web.load(URLRequest(url: door.home!))
      } else {
        door.openHome(URL(string: a[2])!, fingerprint: a[3])
      }
    case "ask":
      door.retries = 170
      door.onFailed = { _ in if door.accepted > 0 { say("the Mac was reached: allowed"); end(0) } }
      door.onPaired = { say("the Mac was reached: allowed"); end(0) }
      door.openHome(URL(string: a[2])!, fingerprint: a[3])
      DispatchQueue.main.asyncAfter(deadline: .now() + 180) { say("no yes within 180 s"); end(3) }
    default: say("usage"); end(2)
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 300) { say("gave up after 300 s"); end(1) }
    app.run()
  }

  static func wait(_ file: String) {
    if let s = try? String(contentsOfFile: file, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines),
      let c = Code(s), c.kind == .pair
    {
      door.open(c)
    } else {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { wait(file) }
    }
  }
}

@MainActor
final class Bare: NSObject, WKNavigationDelegate {  // no answer to the certificate: what the system does by itself
  static let shared = Bare()
  var ended: (Int) -> Void = { _ in }
  func webView(_ w: WKWebView, didFinish n: WKNavigation!) { ended(0) }
  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { ended((e as NSError).code) }
}
