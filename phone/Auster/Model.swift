// What the app shows, and what moves it from one screen to the next (docs/plans/phone-app.md, sections 5 and 6).
import Observation
import UIKit

enum Screen: Equatable {
  enum Scan: Equatable { case first, got, silent, otherKey, mismatch }
  enum Notice: Equatable { case unreachable, starting, busy }
  case opening
  case scan(Scan)
  case noCamera, blocked, unreachable, starting, busy, refused, otherKey
  case pairing
  case chat(Notice?)
}

@MainActor @Observable
final class Model {
  static let shared = Model()

  private(set) var screen = Screen.opening {
    didSet {
      #if AUSTER_TEST
        if screen != oldValue { TestWays.say(self) }
      #endif
    }
  }
  private(set) var question: Code? {  // a code from another Mac, waiting for Go on or Cancel
    didSet {
      #if AUSTER_TEST
        if question != oldValue { TestWays.say(self) }
      #endif
    }
  }
  private(set) var alert: String? {  // the page's, until it has been read
    didSet {
      #if AUSTER_TEST
        TestWays.say(self)
      #endif
    }
  }
  private(set) var export: URL? {  // a file the page exported, until it has been handed on
    didSet {
      #if AUSTER_TEST
        TestWays.say(self)
      #endif
    }
  }
  var settings: Settings? {  // the sheet, while it is open (Settings.swift)
    didSet {
      #if AUSTER_TEST
        TestWays.say(settings, was: oldValue, self)
      #endif
    }
  }
  private(set) var first: First?
  // The page iOS's filter refused (section 5, Blocked): its address as Screen Time's list of allowed websites takes it, the
  // host and the port with no scheme (PM1), and whether it was the first code's.
  struct Blocked: Equatable { var address: String, first: Bool, copied = false }
  private(set) var blocked: Blocked?
  private(set) var kept: Mac?  // the Mac this app belongs to: written only once its chat page has answered
  // A Mac's fingerprint and the name its household gave it, as it last said it (whoami): shown for that Mac alone, and never
  // used to tell one from another.
  private var named = UserDefaults.standard.stringArray(forKey: "macName") ?? [] {
    didSet { if named != oldValue { UserDefaults.standard.set(named, forKey: "macName") } }
  }
  private var called: String { name(of: pending ?? kept) ?? "Your Mac" }
  func name(of mac: Mac?) -> String? { named.count == 2 && named[0] == mac?.fingerprint ? named[1] : nil }
  let chat = Chat()

  @ObservationIgnored private var pending: Mac?
  @ObservationIgnored private var firstFingerprint: String?
  @ObservationIgnored private var agreed: String?
  @ObservationIgnored private var last: String?
  @ObservationIgnored private var misses = 0
  @ObservationIgnored private var alerted: CheckedContinuation<Void, Never>?
  @ObservationIgnored private var active = false
  @ObservationIgnored private var waiting: Task<Void, Never>?  // the one thing the present screen waits for
  @ObservationIgnored private var asking: Task<Void, Never>?
  @ObservationIgnored var profiling: Task<Void, Never>?

  init() {
    kept = UserDefaults.standard.data(forKey: "mac").flatMap { try? JSONDecoder().decode(Mac.self, from: $0) }
    chat.on = { [weak self] in self?.heard($0) }
    chat.alert = { [weak self] in await self?.show(alert: $0) }
    chat.link = { [weak self] in self?.open($0) }
    chat.exported = { [weak self] in self?.export = $0 }
    try? FileManager.default.removeItem(at: Chat.exports)  // left when the app was killed over the share sheet
    if let kept { chat.open(kept, kept.home) } else { screen = .scan(.first) }
  }

  // MARK: the camera

  func read(_ s: String) {
    guard case .scan = screen, question == nil, settings == nil, s != last, let code = Code(s) else { return }
    last = s
    take(code)
  }

  private func take(_ code: Code) {
    let fingerprint: String
    switch code {
    case .trust(_, let f): fingerprint = f
    case .pair(_, let mac):
      fingerprint = mac.fingerprint
      if let f = firstFingerprint, f != fingerprint { return show(.scan(.mismatch)) }
    }
    if let kept, kept.fingerprint != fingerprint, agreed != fingerprint {
      question = code
      return
    }
    switch code {
    case .trust(let url, _): openFirst(url, fingerprint)
    case .pair(let url, let mac): pair(url, mac)
    }
  }

  func goOn() {
    guard let code = question else { return }
    question = nil
    switch code {
    case .trust(_, let f): agreed = f
    case .pair(_, let mac): agreed = mac.fingerprint
    }
    take(code)
  }

  func cancel() {
    question = nil
    last = nil
  }

  private func openFirst(_ url: URL, _ fingerprint: String) {
    firstFingerprint = fingerprint
    first?.close()
    let f = First(url, fingerprint: fingerprint)
    f.on = { [weak self] in
      switch $0 {
      case .otherKey: self?.show(.scan(.otherKey))
      case .blocked:
        self?.closeFirst()  // nothing more from it: Try again begins the scan anew
        self?.blocked = Blocked(address: "\(url.host() ?? ""):\(url.port ?? 80)", first: true)
        self?.show(.blocked)
      case .unreachable: break  // said once 15 s have passed
      }
    }
    first = f
    show(.scan(.got))
    wait(15) { if $0.screen == .scan(.got) { $0.screen = .scan(.silent) } }
  }

  private func pair(_ url: URL, _ mac: Mac) {
    closeFirst()
    pending = mac
    show(.pairing)
    if kept?.fingerprint == mac.fingerprint { return chat.open(mac, url) }
    chat.forget { [weak self] in if self?.pending == mac { self?.chat.open(mac, url) } }
  }

  private func closeFirst() {
    first?.close()
    first = nil
  }

  // MARK: the buttons

  func scan() {
    closeFirst()
    (pending, firstFingerprint, agreed, last) = (nil, nil, nil, nil)
    show(.scan(.first))
  }

  func scanFromIcon() {  // a scan already on goes on
    closeSettings()
    if case .scan = screen { return }
    scan()
  }

  func tryAgain() {
    if screen == .blocked, blocked?.first == true { return scan() }  // the first code's page was blocked: from the start
    show(.opening)
    chat.again()
  }

  func backToChat() {
    guard let kept else { return }
    scan()
    show(.opening)
    chat.open(kept, kept.home)
  }

  func cameraRefused() { if case .scan = screen { show(.noCamera) } }

  // For Screen Time's list, which is in Settings on this same device.
  func copyBlocked() {
    guard let b = blocked else { return }
    UIPasteboard.general.string = b.address
    blocked?.copied = true
  }

  // MARK: what the page asks for

  var showsPage: Bool {
    switch screen {
    case .chat, .pairing: true
    default: false
    }
  }

  private func show(alert text: String) async {
    guard showsPage, alerted == nil else { return }
    await withCheckedContinuation {
      alerted = $0
      alert = text
    }
  }

  func alertRead() {
    alert = nil
    alerted?.resume()
    alerted = nil
  }

  func exportDone() {
    if let export { try? FileManager.default.removeItem(at: export.deletingLastPathComponent()) }
    export = nil
  }

  // MARK: what the chat's web view says

  private func heard(_ e: Chat.Event) {
    switch screen {
    case .scan, .noCamera: if pending == nil { return }  // the page behind the camera does not end the scan
    default: break
    }
    switch e {
    case .pairing: show(.pairing)
    case .up:
      if let pending {
        kept = pending
        UserDefaults.standard.set(try? JSONEncoder().encode(pending), forKey: "mac")
      }
      (pending, agreed) = (nil, nil)
      misses = 0
      leaveOutOfBackup()
      show(.chat(nil))
    case .refused: refused()
    case .starting:
      show(.starting)
      wait(3) { $0.chat.again() }
    case .busy:
      show(.busy)
      wait(5) { $0.chat.again() }
    case .failed(.blocked):
      blocked = (pending ?? kept).map { Blocked(address: "\($0.host):\($0.port)", first: false) }
      show(.blocked)
    case .failed(.otherKey): show(pending == nil ? .otherKey : .scan(.otherKey))
    case .failed(.unreachable):
      show(.unreachable)
      wait(5) { $0.chat.again() }
    }
  }

  func refused() {  // by the Mac: said at once, over nothing
    closeSettings()
    show(.refused)
  }

  private func show(_ s: Screen) {
    waiting?.cancel()
    screen = s
  }

  private func wait(_ seconds: Double, _ then: @escaping (Model) -> Void) {
    waiting = Task { [weak self] in
      try? await Task.sleep(for: .seconds(seconds))
      if !Task.isCancelled, let self { then(self) }
    }
  }

  // MARK: while the chat page is up

  func became(active now: Bool) {
    guard now != active else { return }
    active = now
    asking?.cancel()
    guard now else { return }
    if [.unreachable, .starting, .busy].contains(screen) { chat.again() }
    let back = Date()
    asking = Task { [weak self] in
      while !Task.isCancelled {
        await self?.ask()
        try? await Task.sleep(for: .seconds(4))
        if !Task.isCancelled { await self?.mend(back) }
        try? await Task.sleep(for: .seconds(6))
      }
    }
  }

  // Put down with the chat up, the page is given time to send what it has not yet sent (Chat.linger).
  func went(behind: Bool) {
    if behind, case .chat = screen { chat.linger() } else if !behind { chat.back() }
    if !behind { blocked?.copied = false }  // back from Settings, where something else may have been copied since
  }

  // An answer cut short while the app was away: the page is loaded again where it was, and picks it up (section 6).
  private func mend(_ back: Date) async {
    guard screen == .chat(nil), await chat.cutShort(since: back), screen == .chat(nil) else { return }
    chat.again()
  }

  private func ask() async {
    guard case .chat = screen, let r = await chat.ask(), case .chat = screen else { return }
    if r.who.status == 401 { return refused() }
    learn(r.who)
    misses = r.who.status == 0 && r.health == 0 ? misses + 1 : 0
    if misses == 0 { screen = .chat(![502, 503].contains(r.health) ? nil : r.busy ? .busy : .starting) }
    if misses >= 2 { screen = .chat(.unreachable) }
  }

  func learn(_ w: Chat.Who) {
    if w.status == 200, let kept { named = w.mac.map { [kept.fingerprint, $0] } ?? [] }
  }

  // MARK: the backup

  // The credential and the conversations are in the store's folder. The folder is marked, not its files: WebKit writes
  // the cookies' file anew each time.
  private func leaveOutOfBackup() {
    let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
    let id = Chat.storeID.uuidString.lowercased()
    guard
      let all = FileManager.default.enumerator(
        at: library.appending(path: "WebKit"), includingPropertiesForKeys: nil)
    else { return }
    for case var u as URL in all where u.lastPathComponent.lowercased() == id {
      var v = URLResourceValues()
      v.isExcludedFromBackup = true
      try? u.setResourceValues(v)
      all.skipDescendants()
    }
  }
}

// MARK: the words (section 5)

struct Words: Equatable {
  var title = ""
  var text = ""
  var address = ""  // the Blocked screen's, with a button that copies it
  var then = ""  // and what follows it there, over the last button
  var more = ""
}

extension Model {
  static var device: String { UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone" }

  static var question: Words {
    Words(
      title: "A different Mac",
      text: "This code is from a different Mac, or Auster was installed again on yours. Go on only if whoever runs your Mac "
        + "showed you this code. The pairing this \(device) has now ends, and the conversations kept on it are removed.")
  }

  var words: Words {
    let device = Model.device
    switch screen {
    case .opening, .pairing, .chat(nil): return Words()
    case .scan(.first):
      return Words(
        text: "Point this \(device) at the code on the Mac's screen.",
        more: "No code there? Ask whoever runs the Mac to run `auster pair`.")
    case .scan(.got): return Words(text: "Got it. Keep pointing: a second code is coming.")
    case .scan(.silent):
      return Words(
        text: "The Mac isn't answering this \(device). Check that it's on the home Wi-Fi, not a guest network, "
          + "with any VPN off.")
    case .scan(.otherKey):
      return Words(text: "The Mac that answered isn't the one that showed this code. Tell whoever runs the Mac.")
    case .scan(.mismatch):
      return Words(text: "That code is from another Mac. Point this \(device) at the Mac you started with.")
    case .noCamera:
      return Words(
        title: "Auster needs the camera to read the Mac's code.",
        more: "On a child's device, Screen Time may have turned the camera off.")
    case .blocked:
      return Words(
        title: "This \(device)'s Screen Time settings are blocking your Mac.",
        text: "A parent can allow it. In Settings, under Screen Time, they add this website to the ones allowed:",
        address: blocked?.address ?? "",
        then: blocked?.first == true
          ? "Then tap Try again and scan the Mac's code once more. If Auster shows a second address, add that one too."
          : "Then tap Try again.")
    case .unreachable:
      return Words(
        title: "Can't reach your Mac.",
        text: "Auster works at home, with this \(device) on the home Wi-Fi and any VPN off. If that's so, the Mac may be "
          + "off or asleep, or waiting after a restart: ask whoever set up Auster to log in to the Mac and open Auster "
          + "there. This "
          + "\(device) keeps trying.")
    case .starting: return Words(title: "Auster is starting on your Mac.")
    case .busy:
      return Words(
        title: "\(called) is busy",
        text: "Another program on it, such as a game, is using the memory Auster needs. Auster comes back by itself, a few "
          + "minutes after that program is closed.")
    case .refused:
      return Words(
        title: "This \(device) isn't paired with your Mac any more.",
        text: "Ask whoever runs the Mac to run `auster pair`, then scan the code.")
    case .otherKey:
      return Words(
        title: "This isn't the Mac this \(device) was paired with.",
        text: "If Auster was installed again, scan a new code. If not, ask whoever runs the Mac first.")
    case .chat(.unreachable): return Words(text: "Can't reach your Mac")
    case .chat(.starting): return Words(text: "Auster is starting on your Mac")
    case .chat(.busy): return Words(text: "\(called) is busy with another program")
    }
  }
}
