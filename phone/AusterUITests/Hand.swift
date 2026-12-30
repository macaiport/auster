// The hand of phone/test (docs/plans/app-store.md, section 14): it presses what a person would press, finding it by the
// name VoiceOver gives it, and lets Apple's accessibility audit look at the screen. It knows no screen by itself: an
// order is a file `order` in the folder HAND, which it takes, and its `answer` is a file beside it. `ok` is a yes.
//
//   press NAME    the button of that name, pressed
//   size NAME     its width and height, in points
//   swipe         the sheet, down
//   key ,         Command and that key, on a keyboard
//   text WORDS    a text that is those words exactly: its height, and how many links the screen has
//   names NAME    how many buttons have that name
//   audit KINDS   Apple's accessibility audit of the screen, these kinds left out (contrast, clipped)
//   tree          what is on the screen, to be read
//   end
import XCTest

final class Hand: XCTestCase {
  @MainActor
  func testHand() throws {
    let env = ProcessInfo.processInfo.environment
    let folder = URL(filePath: try XCTUnwrap(env["HAND"])), order = folder.appending(path: "order")
    let id = try XCTUnwrap(env["APP_ID"])
    continueAfterFailure = true
    try "ok".write(to: folder.appending(path: "answer"), atomically: true, encoding: .utf8)
    while FileManager.default.fileExists(atPath: folder.path()) {
      guard let text = try? String(contentsOf: order, encoding: .utf8) else {
        usleep(100_000)
        continue
      }
      try FileManager.default.removeItem(at: order)
      let words = text.trimmingCharacters(in: .newlines).split(separator: " ", maxSplits: 1).map(String.init)
      if words.first == "end" { return }
      let app = XCUIApplication(bundleIdentifier: id)  // a new one for each order: the script may have opened the app again
      if app.state != .runningForeground { app.activate() }
      let said = answer(app, words.first ?? "", words.count > 1 ? words[1] : "")
      try said.write(to: folder.appending(path: "answer"), atomically: true, encoding: .utf8)
    }
  }

  @MainActor
  private func answer(_ app: XCUIApplication, _ order: String, _ what: String) -> String {
    let named = NSPredicate(format: "label == %@", what)
    switch order {
    case "press":
      let b = app.buttons.matching(named).firstMatch
      guard b.waitForExistence(timeout: 5) else { return "there is no button \(what)" }
      guard b.isHittable else { return "\(what) can't be pressed: something is over it" }
      b.tap()
      return "ok"
    case "size":
      let b = app.buttons.matching(named).firstMatch
      return b.waitForExistence(timeout: 5) ? "ok \(Int(b.frame.width.rounded())) \(Int(b.frame.height.rounded()))" : "there is no button \(what)"
    case "swipe":
      let bar = app.navigationBars.firstMatch
      guard bar.waitForExistence(timeout: 5) else { return "there is no sheet" }
      bar.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5))
        .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.98)), withVelocity: .fast, thenHoldForDuration: 0)
      return "ok"
    case "key":
      app.typeKey(what, modifierFlags: .command)
      return "ok"
    case "text":
      let t = app.staticTexts.matching(named).firstMatch
      guard t.waitForExistence(timeout: 5) else { return "there is no text \(what)" }
      return "ok \(Int(t.frame.height)) \(app.links.count)"
    case "names": return "ok \(app.buttons.matching(named).count)"
    case "audit": return audit(app, what.split(separator: " ").map(String.init))
    case "tree": return app.debugDescription
    default: return "no such order"
    }
  }

  // Passed over, and looked at in phone/test's pictures: the chat's page, which is the engine's; text that does not grow, since
  // it names iOS's own parts; `nearly` enough contrast, which is iOS's own blue and grey on its own controls; the contrast
  // of iOS's Done and of a row cut by the sheet's edge, which it measures wrong, as it does any text on a material.
  @MainActor
  private func audit(_ app: XCUIApplication, _ out: [String]) -> String {
    var kinds = XCUIAccessibilityAuditType.all.subtracting(.dynamicType)
    if out.contains("contrast") { kinds.subtract(.contrast) }
    if out.contains("clipped") { kinds.subtract(.textClipped) }
    for _ in 0..<10 {  // an app just opened is not known to it at once
      do { try app.performAccessibilityAudit(for: .trait); break } catch { sleep(1) }
    }
    var found: [String] = []
    let page = app.webViews.firstMatch, sheet = app.collectionViews.firstMatch
    do {
      try app.performAccessibilityAudit(for: kinds) { issue in
        let e = issue.element, name = e?.label ?? "-"
        if let e, page.exists, page.frame.contains(e.frame),
          page.descendants(matching: e.elementType).matching(NSPredicate(format: "label == %@", name)).count > 0
        { return true }
        if issue.auditType == .contrast {
          if issue.compactDescription.contains("nearly") || name == "Done" { return true }
          if let e, sheet.exists, e.frame.maxY > sheet.frame.maxY - 60 { return true }
        }
        // an address shown to be copied: support's, and on the Blocked screen the Mac's, a host and a port
        if issue.auditType == .sufficientElementDescription, name.contains("@") || name.wholeMatch(of: /[a-z0-9.-]+:[0-9]+/) != nil { return true }
        if issue.auditType == .elementDetection, sheet.exists { return true }  // words behind the sheet, which an iPad shows round it
        found.append("\(issue.compactDescription) [\(name)]")
        return true
      }
    } catch { found.append("the audit did not run: \(error)") }
    return found.isEmpty ? "ok" : found.joined(separator: "; ")
  }
}
