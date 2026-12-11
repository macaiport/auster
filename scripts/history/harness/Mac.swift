// HMMac: the harness (Harness.swift) in a window of its own on the Mac, IO's path its one argument. The window is put
// off the screen, and the web view told to ignore whether it is covered, so that its page counts as shown whether or
// not the screen is locked: `hide` takes the window out, `show` puts it back.
import AppKit
import WebKit

@MainActor
enum Shell {
  static var window: NSWindow?
  static func shown(_ on: Bool) { if on { window?.orderFrontRegardless() } else { window?.orderOut(nil) } }
}

@main
struct HMMac {
  @MainActor static var harness: Harness?
  static func main() {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    MainActor.assumeIsolated {
      let h = Harness(io: URL(fileURLWithPath: CommandLine.arguments[1]))
      let w = NSWindow(contentRect: NSRect(x: -4000, y: -4000, width: 1100, height: 900), styleMask: [.borderless],
        backing: .buffered, defer: false)
      w.contentView = h.web
      let sel = NSSelectorFromString("_setWindowOcclusionDetectionEnabled:")
      if h.web.responds(to: sel) {
        typealias F = @convention(c) (AnyObject, Selector, Bool) -> Void
        unsafeBitCast(h.web.method(for: sel), to: F.self)(h.web, sel, false)
        h.note("occlusion detection off")
      }
      w.orderFrontRegardless()
      Shell.window = w
      harness = h
    }
    app.run()
  }
}
