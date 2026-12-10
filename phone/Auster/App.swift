// The Auster app for iPhone and iPad (docs/plans/phone-app.md): it reads the two codes `auster pair` shows on the Mac,
// and from then on is the chat page, kept to that Mac and its key.
import SwiftUI
import WebKit

@main
struct AusterApp: App {
  @State private var model = Model()
  @Environment(\.scenePhase) private var phase

  var body: some Scene {
    WindowGroup {
      Root(model: model)
        .onChange(of: phase, initial: true) { _, now in model.became(active: now == .active) }
        #if AUSTER_TEST
          .task { await TestWays.run(model) }
        #endif
    }
  }
}

struct Root: View {
  let model: Model

  private var showsPage: Bool {
    switch model.screen {
    case .chat, .pairing: true
    default: false
    }
  }

  var body: some View {
    ZStack {
      VStack(spacing: 0) {
        Page(web: model.chat.web).ignoresSafeArea(.container, edges: .bottom)
        if model.screen == .pairing {
          Button("Scan again") { model.scan() }.buttonStyle(.bordered).controlSize(.large).padding()
        }
      }
      .accessibilityHidden(!showsPage)
      if case .chat(.some) = model.screen {
        Text(model.words.text).font(.callout).padding(.horizontal, 16).padding(.vertical, 8)
          .background(.regularMaterial, in: .capsule).padding(.top, 8)
          .frame(maxHeight: .infinity, alignment: .top).allowsHitTesting(false)
      }
      if !showsPage { cover }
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
        Button("Try again") { model.tryAgain() }.buttonStyle(.borderedProminent)
      }
    case .unreachable:
      Message(words: model.words) {
        Button("Try again") { model.tryAgain() }.buttonStyle(.borderedProminent)
        Button("Scan a new code") { model.scan() }
      }
    case .starting: Message(words: model.words) { ProgressView() }
    case .refused, .otherKey:
      Message(words: model.words) {
        Button("Scan the code") { model.scan() }.buttonStyle(.borderedProminent)
      }
    case .chat, .pairing: EmptyView()
    }
  }
}

// The command in its own type, and on one line wherever it fits.
private func marked(_ s: String) -> Text { Text(.init(s.replacingOccurrences(of: "auster pair", with: "auster\u{a0}pair"))) }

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
      VStack(spacing: 8) {
        marked(model.words.text).font(.title3)
        if !model.words.more.isEmpty { marked(model.words.more).font(.footnote) }
        if model.kept != nil { Button("Back to the chat") { model.backToChat() }.padding(.top, 4) }
      }
      .multilineTextAlignment(.center).padding().frame(maxWidth: .infinity)
      .background(.regularMaterial)
    }
    .onChange(of: model.words) { _, w in AccessibilityNotification.Announcement(w.text).post() }
  }
}

struct Page: UIViewRepresentable {
  let web: WKWebView
  func makeUIView(context: Context) -> WKWebView { web }
  func updateUIView(_ v: WKWebView, context: Context) {}
}
