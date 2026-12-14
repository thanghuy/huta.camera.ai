import SwiftUI
import AVFoundation

/// Live camera picture for SwiftUI (fills the viewfinder box).
///
/// The `AVCaptureVideoPreviewLayer` lives in one `LayerView` that the screen keeps for its
/// whole life: when the layout turns (portrait ↔ landscape) the new box borrows it
/// instead of putting a second preview layer on the session.
struct CameraPreview: UIViewRepresentable {
    let layerView: LayerView
    /// `AVCaptureConnection.videoRotationAngle` that shows the picture upright in this box.
    let rotationAngle: CGFloat
    /// Changes when the camera is configured or flipped: its preview connection is new.
    let cameraRevision: Int

    final class LayerView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            previewLayer.videoGravity = .resizeAspectFill
            autoresizingMask = [.flexibleWidth, .flexibleHeight]
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

        func turn(to angle: CGFloat) {
            guard let connection = previewLayer.connection,
                  connection.videoRotationAngle != angle,
                  connection.isVideoRotationAngleSupported(angle) else { return }
            connection.videoRotationAngle = angle
        }
    }

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.clipsToBounds = true
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        if layerView.superview !== container {
            layerView.removeFromSuperview()
            layerView.frame = container.bounds
            container.addSubview(layerView)
        }
        layerView.turn(to: rotationAngle)
    }
}
