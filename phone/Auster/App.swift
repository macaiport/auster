// The Auster app for iPhone and iPad (docs/plans/phone-app.md): it reads the two codes `auster pair` shows on the Mac,
// and from then on is the chat page, kept to that Mac and its key.
import SwiftUI
import WebKit

@main
struct AusterApp: App {
  @UIApplicationDelegateAdaptor private var delegate: Delegate
  @Environment(\.scenePhase) private var phase
  private var model: Model { .shared }  // not kept here: this value is made before the app runs (Chat.init)

  var body: some Scene {
    WindowGroup {
      Root(model: model)
        .onChange(of: phase, initial: true) { _, now in
          model.became(active: now == .active)
          model.went(behind: now == .background)
        }
        #if AUSTER_TEST
          .task { await TestWays.run(model) }
        #endif
    }
  }
}

// Scan a code, on the icon (Info.plist): as the app opens, and while it runs.
final class Delegate: NSObject, UIApplicationDelegate {
  func application(
    _ a: UIApplication, configurationForConnecting s: UISceneSession, options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    if options.shortcutItem != nil { Model.shared.scanFromIcon() }
    let c = UISceneConfiguration(name: nil, sessionRole: s.role)
    c.delegateClass = IconActions.self
    return c
  }
}

final class IconActions: NSObject, UIWindowSceneDelegate {
  func windowScene(_ s: UIWindowScene, performActionFor item: UIApplicationShortcutItem) async -> Bool {
    Model.shared.scanFromIcon()
    return true
  }
}

struct Root: View {
  let model: Model

  var body: some View {
    ZStack {
      VStack(spacing: 0) {
        if case .chat = model.screen {  // over the page, which has a header of its own with no free corner (AS9)
          ZStack {
            Text("Auster").font(.headline).accessibilityAddTraits(.isHeader)
              .dynamicTypeSize(...DynamicTypeSize.xxxLarge).accessibilityShowsLargeContentViewer()
            SettingsButton(model: model).frame(maxWidth: .infinity, alignment: .trailing)
          }
          .padding(.horizontal, 8)
        }
        Page(web: model.chat.web).ignoresSafeArea(.container, edges: .bottom).overlay(alignment: .top) {
          if case .chat(.some) = model.screen {
            Text(model.words.text).font(.callout).multilineTextAlignment(.center).padding(.horizontal, 16).padding(.vertical, 8)
              .background(.regularMaterial, in: .rect(cornerRadius: 20)).padding([.horizontal, .top], 8)  // a long name takes two lines
              .allowsHitTesting(false)
          }
        }
        if model.screen == .pairing {
          Button("Scan again") { model.scan() }.buttonStyle(.bordered).controlSize(.large).padding()
        }
      }
      .accessibilityHidden(!model.showsPage)
      .alert(model.alert ?? "", isPresented: .constant(model.alert != nil && model.settings == nil)) {
        Button("OK") { model.alertRead() }
      }
      .sheet(isPresented: Binding(get: { model.export != nil && model.settings == nil }, set: { if !$0 { model.exportDone() } })) {
        if let file = model.export { Share(file: file) { model.exportDone() }.presentationDetents([.medium, .large]) }
      }
      if !model.showsPage {
        VStack(spacing: 0) {
          if model.hasSettings {
            SettingsButton(model: model).frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal, 8)
          }
          cover
        }
        .fill()
      }
    }
    .sheet(item: Binding(get: { model.settings }, set: { if $0 == nil { model.closeSettings() } })) {
      SettingsSheet(model: model, settings: $0)
    }
    .alert(Model.question.title, isPresented: .constant(model.question != nil)) {
      Button("Go on") { model.goOn() }
      Button("Cancel", role: .cancel) { model.cancel() }
    } message: {
      Text(Model.question.text)
    }
  }

  @ViewBuilder private var cover: some View {
    switch model.screen {
    case .scan: ScanScreen(model: model)
    case .opening: ProgressView().controlSize(.large).fill()
    case .noCamera:
      Message(words: model.words) {
        Button("Open Settings") { UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) }
          .buttonStyle(.borderedProminent)
        if model.kept != nil { Button("Back to the chat") { model.backToChat() } }
      }
    case .blocked:
      Message(words: model.words) {
        VStack(spacing: 12) {
          Text(verbatim: model.words.address).font(.body.monospaced().bold()).textSelection(.enabled)
          Button(model.blocked?.copied == true ? "Copied" : "Copy the address") { model.copyBlocked() }
            .buttonStyle(.bordered).tint(.primary)  // blue is hard to read on this grey
        }
        Text(model.words.then)
        Button("Try again") { model.tryAgain() }.buttonStyle(.borderedProminent)
      }
    case .unreachable:
      Message(words: model.words) {
        Button("Try again") { model.tryAgain() }.buttonStyle(.borderedProminent)
        Button("Scan a new code") { model.scan() }
      }
    case .starting, .busy: Message(words: model.words) { ProgressView() }
    case .refused, .otherKey:
      Message(words: model.words) {
        Button("Scan the code") { model.scan() }.buttonStyle(.borderedProminent)
      }
    case .chat, .pairing: EmptyView()
    }
  }
}

// The command in its own type, and on one line wherever it fits.
func marked(_ s: String) -> Text { Text(.init(s.replacingOccurrences(of: "auster pair", with: "auster\u{a0}pair"))) }

extension View {
  func fill() -> some View {
    frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(uiColor: .systemBackground))
  }
}

struct Message<Buttons: View>: View {
  let words: Words
  @ViewBuilder let buttons: Buttons

  var body: some View {
    ViewThatFits(in: .vertical) {
      content
      ScrollView { content }
    }
    .fill()
  }

  private var content: some View {
    VStack(spacing: 16) {
      Text(words.title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
      if !words.text.isEmpty { marked(words.text) }
      buttons.controlSize(.large).padding(.top, 8)
      if !words.more.isEmpty { marked(words.more).font(.footnote).foregroundStyle(.secondary) }
    }
    .fixedSize(horizontal: false, vertical: true)  // or a title is cut short at the largest text
    .multilineTextAlignment(.center).frame(maxWidth: 440).padding(24)
  }
}

struct ScanScreen: View {
  let model: Model

  var body: some View {
    ZStack(alignment: .bottom) {
      if let first = model.first { Page(web: first.web).id(ObjectIdentifier(first)).accessibilityHidden(true) }
      Camera(read: { model.read($0) }, refused: { model.cameraRefused() }).ignoresSafeArea()
      if model.kept != nil {
        SettingsButton(model: model).background(.regularMaterial, in: .circle).tint(.primary).padding(8)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
      }
      VStack(spacing: 8) {
        marked(model.words.text).font(.title3)
        if !model.words.more.isEmpty { marked(model.words.more).font(.footnote) }
        Group {
          if model.kept != nil { Button("Back to the chat") { model.backToChat() } } else { SettingsButton(model: model, bordered: true) }
        }
        .buttonStyle(.bordered).tint(.primary).padding(.top, 4)  // blue is hard to read on this grey
      }
      .multilineTextAlignment(.center).padding().frame(maxWidth: .infinity)
      .background(.regularMaterial)
    }
    .onChange(of: model.words) { _, w in AccessibilityNotification.Announcement(w.text).post() }
  }
}

struct Share: UIViewControllerRepresentable {
  let file: URL
  let done: () -> Void

  func makeUIViewController(context: Context) -> UIActivityViewController {
    let c = UIActivityViewController(activityItems: [file], applicationActivities: nil)
    c.completionWithItemsHandler = { _, _, _, _ in done() }
    return c
  }
  func updateUIViewController(_ c: UIActivityViewController, context: Context) {}
}

struct Page: UIViewRepresentable {
  let web: WKWebView
  func makeUIView(context: Context) -> WKWebView { web }
  func updateUIView(_ v: WKWebView, context: Context) {}
}
