// Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M9): the iPhone half of the throwaway app. It opens on
// the camera, reads the two codes `auster pair` shows, one after the other, and then is the chat page. Opened again, it
// goes straight to the chat page. Its log is Documents/m9.log, which m9.sh fetches from the phone; it holds times and
// steps, never a code, a name or an address.
//
// Launch arguments, for m9.sh: -check YES (once the chat page is up, the device's record and a streamed answer, timed,
// into the log); -reset YES (forget the Mac and begin again).
import AVFoundation
import SwiftUI
import WebKit

@main
struct M9App: App {
  @StateObject private var model = Model()
  var body: some Scene { WindowGroup { MainView(model: model) } }
}

@MainActor
final class Model: ObservableObject {
  @Published var scanning = true
  @Published var words = "Point this iPhone at the code on the Mac's screen."
  let door = Door(store: .default())
  private let d = UserDefaults.standard
  private let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("m9.log")
  private var last: Code?
  private var checked = false

  init() {
    door.log = { [weak self] in self?.log($0) }
    door.onTrusted = { [weak self] in self?.words = "Now point it at the new code on the Mac's screen." }
    door.onFailed = { [weak self] in self?.words = $0 }
    door.onPaired = { [weak self] in self?.paired() }
    log("opened, iOS \(UIDevice.current.systemVersion)")
    if d.bool(forKey: "reset") {
      d.removeObject(forKey: "home")
      d.removeObject(forKey: "fingerprint")
      WKWebsiteDataStore.default().removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) {}
    } else if let h = d.url(forKey: "home"), let f = d.string(forKey: "fingerprint") {
      scanning = false
      door.openHome(h, fingerprint: f)
    }
  }

  func read(_ s: String) {
    guard let c = Code(s), c != last else { return }
    last = c
    door.open(c)
  }

  private func paired() {
    scanning = false
    d.set(door.home, forKey: "home")
    d.set(door.fingerprint, forKey: "fingerprint")
    guard d.bool(forKey: "check"), !checked else { return }
    checked = true
    door.check { [weak self] in self?.log("check: \($0)") }
  }

  func log(_ s: String) {
    let line = "\(Date().formatted(.iso8601.time(includingFractionalSeconds: true))) \(s)\n"
    if let h = try? FileHandle(forWritingTo: file) {
      h.seekToEndOfFile()
      h.write(Data(line.utf8))
      try? h.close()
    } else {
      try? Data(line.utf8).write(to: file)
    }
  }
}

struct MainView: View {
  @ObservedObject var model: Model
  var body: some View {
    ZStack {
      WebHost(web: model.door.web).ignoresSafeArea(.container, edges: .bottom)
      if model.scanning {
        ZStack(alignment: .bottom) {
          Scanner(model: model).ignoresSafeArea()
          Text(model.words).font(.title3).multilineTextAlignment(.center).padding()
            .frame(maxWidth: .infinity).background(.regularMaterial)
        }
      }
    }
  }
}

struct WebHost: UIViewRepresentable {
  let web: WKWebView
  func makeUIView(context: Context) -> WKWebView { web }
  func updateUIView(_ v: WKWebView, context: Context) {}
}

struct Scanner: UIViewRepresentable {
  let model: Model
  func makeUIView(context: Context) -> CameraView { CameraView(model: model) }
  func updateUIView(_ v: CameraView, context: Context) {}
  static func dismantleUIView(_ v: CameraView, coordinator: ()) { v.stop() }
}

final class CameraView: UIView, AVCaptureMetadataOutputObjectsDelegate {
  private let session = AVCaptureSession()
  private let queue = DispatchQueue(label: "camera")
  private let model: Model
  override static var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

  init(model: Model) {
    self.model = model
    super.init(frame: .zero)
    backgroundColor = .black
    AVCaptureDevice.requestAccess(for: .video) { ok in
      DispatchQueue.main.async { ok ? self.start() : self.denied() }
    }
  }
  required init?(coder: NSCoder) { nil }

  private func denied() {
    model.log("camera refused")
    model.words = "This needs the camera to read the code. Allow it in Settings."
  }

  private func start() {
    model.log("camera allowed")
    let out = AVCaptureMetadataOutput()
    guard let cam = AVCaptureDevice.default(for: .video), let input = try? AVCaptureDeviceInput(device: cam),
      session.canAddInput(input), session.canAddOutput(out)
    else { return model.log("no camera") }
    session.addInput(input)
    session.addOutput(out)
    out.setMetadataObjectsDelegate(self, queue: .main)
    out.metadataObjectTypes = [.qr]
    let preview = layer as! AVCaptureVideoPreviewLayer
    preview.session = session
    preview.videoGravity = .resizeAspectFill
    queue.async { [session] in session.startRunning() }
  }

  func stop() { queue.async { [session] in session.stopRunning() } }

  func metadataOutput(_ o: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject], from c: AVCaptureConnection) {
    for case let q as AVMetadataMachineReadableCodeObject in objects { if let s = q.stringValue { model.read(s) } }
  }
}
