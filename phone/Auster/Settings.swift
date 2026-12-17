// The Settings sheet (docs/plans/app-store.md, section 5): who this device is to its Mac, a new code, help. It is over
// whatever screen is there and leaves it as it was. All it shows is the model's.
import SwiftUI

struct Settings: Equatable, Identifiable {
  enum Section: String {
    case noMac = "No Mac yet", profile = "Profile", scan = "Scan a new code", email = "Email support", help = "Help"
    case privacy = "Privacy", about = "About"
  }
  enum Profile: Equatable { case asking, known(Chat.Who), silent }
  let id = 0
  let sections: [Section]
  var profile = Profile.asking  // asked each time the sheet opens, and gone with it: never another pairing's
  var noMail = false            // nothing on this device opened the address: it is shown, to be copied
  var copied = false
}

extension Model {
  static let support = "support@auster.build"
  static var version: String {
    let i = Bundle.main.infoDictionary ?? [:]
    return "\(i["CFBundleShortVersionString"] ?? "") (\(i["CFBundleVersion"] ?? ""))"
  }

  // The covers it is on. The scan has its own place for it, and the pages none: theirs is the Mac's question.
  var hasSettings: Bool {
    switch screen {
    case .noCamera, .blocked, .unreachable, .starting, .busy, .refused, .otherKey: true
    case .opening, .scan, .pairing, .chat: false
    }
  }

  func openSettings() {
    guard settings == nil, question == nil, alert == nil, export == nil else { return }  // one thing over the screen at a time
    let rest: [Settings.Section] = [.email, .help, .privacy, .about]
    settings = Settings(sections: kept == nil ? [.noMac] + rest : [.profile, .scan] + rest)
    guard kept != nil else { return }
    profiling = Task { [weak self] in
      guard let w = await self?.chat.whoami(), !Task.isCancelled, let self, self.settings != nil else { return }
      if w.status == 401, self.showsPage { return self.refused() }
      self.learn(w)
      self.settings?.profile = w.status == 200 ? .known(w) : .silent
    }
  }

  func closeSettings() {
    profiling?.cancel()
    settings = nil
  }

  func scanNew() {
    closeSettings()
    scan()
  }

  // The person sends it, from their own mail app. Nothing of the Mac, the account or the device's name is in it.
  func email() {
    var c = URLComponents()
    (c.scheme, c.path) = ("mailto", Model.support)
    let d = UIDevice.current
    c.queryItems = [
      URLQueryItem(name: "subject", value: "Auster on \(Model.device)"),
      URLQueryItem(
        name: "body", value: "\r\n\r\n\r\nAuster \(Model.version)\r\n\(Model.device)\r\n\(d.systemName) \(d.systemVersion)"),
    ]
    open(c.url!) { [weak self] in self?.settings?.noMail = !$0 }
  }

  func copyAddress() {
    UIPasteboard.general.string = Model.support
    settings?.copied = true
  }

  func help() { open(URL(string: "https://auster.build/help/")!) }
  func privacy() { open(URL(string: "https://auster.build/privacy/")!) }

  // Every address the app hands to the device, by this one way; none is loaded in the app.
  func open(_ u: URL, _ opened: @escaping @MainActor (Bool) -> Void = { _ in }) {
    #if AUSTER_TEST
      if let did = TestWays.open(u) { return opened(did) }
    #endif
    UIApplication.shared.open(u) { did in Task { @MainActor in opened(did) } }
  }

  // Why the profile holds no name. On some screens the Mac does answer, and something else is wrong.
  var silence: String {
    switch screen {
    case .chat, .unreachable: "The Mac isn't answering, so your name can't be shown just now."
    default: "Your name can't be shown just now."
    }
  }
}

// At the top of every screen of the app's own but the scan of a device with no Mac, which says in words what it opens.
struct SettingsButton: View {
  let model: Model
  var bordered = false  // a border adds its own 14 points to the height

  var body: some View {
    if model.kept == nil {
      Button { model.openSettings() } label: { Text("About Auster").frame(minHeight: bordered ? 30 : 44).contentShape(.rect) }
    } else {
      Button { model.openSettings() } label: {
        Image(systemName: "gearshape").font(.title3).frame(width: 44, height: 44).contentShape(.rect)
      }
      .accessibilityLabel("Settings").keyboardShortcut(",")
      .dynamicTypeSize(...DynamicTypeSize.xxxLarge).accessibilityShowsLargeContentViewer()  // a bar's button keeps its size, as iOS's do
    }
  }
}

struct SettingsSheet: View {
  let model: Model
  let settings: Settings

  var body: some View {
    NavigationStack {
      Form { ForEach(settings.sections, id: \.self) { section($0) } }
        .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { model.closeSettings() }.keyboardShortcut(.cancelAction)
          }
        }
    }
  }

  @ViewBuilder private func section(_ s: Settings.Section) -> some View {
    switch s {
    case .noMac: Section { Text("Auster runs on a Mac in your home. Set it up at auster.build.") }
    case .profile: Section("Profile") { profile }
    case .scan:
      Section {
        Button(s.rawValue) { model.scanNew() }
      } footer: {
        marked("For a new code, ask whoever runs the Mac to run `auster pair`.")
      }
    case .email:
      Section {
        Button(s.rawValue) { model.email() }
        if settings.noMail {
          VStack(alignment: .leading, spacing: 4) {
            Text("No mail app opened. Write to:")
            Text(verbatim: Model.support).textSelection(.enabled)
          }
          Button(settings.copied ? "Copied" : "Copy") { model.copyAddress() }.accessibilityLabel(settings.copied ? "Copied" : "Copy the address")
        }
      } footer: {
        Text("Opens your mail app.")
      }
    case .help: Button(s.rawValue) { model.help() }
    case .privacy: Button(s.rawValue) { model.privacy() }
    case .about:
      Section {
        LabeledContent("Version", value: Model.version)
      } footer: {
        Text("Auster is a chat with an AI that runs on a Mac in your home. What you write goes to that Mac and no further.")
      }
    }
  }

  @ViewBuilder private var profile: some View {
    switch settings.profile {
    case .asking: ProgressView()
    case .known(let w):
      row("Name", w.account)
      row("This \(Model.device)", w.device)
      row("Kind", w.kind)
    case .silent: Text(model.silence)
    }
    if let mac = model.name(of: model.kept) { row("Mac", mac) }
  }

  // The Mac's words as they are, on one line; VoiceOver has them whole.
  @ViewBuilder private func row(_ name: String, _ value: String) -> some View {
    if !value.isEmpty { LabeledContent(name) { Text(verbatim: value).lineLimit(1) } }
  }
}
