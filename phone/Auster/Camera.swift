// The camera, reading QR codes and nothing else: it takes no picture and keeps none.
@preconcurrency import AVFoundation
import SwiftUI

struct Camera: UIViewRepresentable {
  let read: (String) -> Void
  let refused: () -> Void
  func makeUIView(context: Context) -> CameraView { CameraView(read: read, refused: refused) }
  func updateUIView(_ v: CameraView, context: Context) {}
  static func dismantleUIView(_ v: CameraView, coordinator: ()) { v.stop() }
}

final class CameraView: UIView, AVCaptureMetadataOutputObjectsDelegate {
  private let session = AVCaptureSession()  // configured here before it runs, then started and stopped on `queue` alone
  private let queue = DispatchQueue(label: "camera")
  private let read: (String) -> Void
  private var level: AVCaptureDevice.RotationCoordinator?
  private var levelling: NSKeyValueObservation?
  override static var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
  private var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }

  init(read: @escaping (String) -> Void, refused: @escaping () -> Void) {
    self.read = read
    super.init(frame: .zero)
    backgroundColor = .black
    #if !AUSTER_TEST
      Task { if await AVCaptureDevice.requestAccess(for: .video) { start() } else { refused() } }
    #endif
  }
  required init?(coder: NSCoder) { nil }

  private func start() {
    let out = AVCaptureMetadataOutput()
    guard let camera = AVCaptureDevice.default(for: .video), let input = try? AVCaptureDeviceInput(device: camera),
      session.canAddInput(input), session.canAddOutput(out)
    else { return }
    session.addInput(input)
    session.addOutput(out)
    out.setMetadataObjectsDelegate(self, queue: .main)
    out.metadataObjectTypes = [.qr]
    preview.session = session
    preview.videoGravity = .resizeAspectFill
    let c = AVCaptureDevice.RotationCoordinator(device: camera, previewLayer: preview)
    level = c
    levelling = c.observe(\.videoRotationAngleForHorizonLevelPreview, options: [.initial, .new]) { [weak self] c, _ in
      let angle = c.videoRotationAngleForHorizonLevelPreview
      DispatchQueue.main.async { self?.preview.connection?.videoRotationAngle = angle }
    }
    queue.async { [session] in session.startRunning() }
  }

  func stop() { queue.async { [session] in session.stopRunning() } }

  nonisolated func metadataOutput(
    _ o: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject], from c: AVCaptureConnection
  ) {
    let codes = objects.compactMap { ($0 as? AVMetadataMachineReadableCodeObject)?.stringValue }
    MainActor.assumeIsolated { codes.forEach(read) }
  }
}
