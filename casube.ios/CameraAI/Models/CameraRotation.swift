// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
import CoreGraphics

/// Turns a camera's picture upright. Not every sensor is mounted the same way (the
/// square front sensor of recent iPhones isn't), so the angle that is upright in portrait
/// is asked from the system per camera and the rest follows from how the phone is held.
enum CameraRotation {
    /// Upright-in-portrait angle of the classic sensors, used until the system says.
    static let defaultPortraitAngle: CGFloat = 90

    /// `AVCaptureConnection.videoRotationAngle` for an upright picture. Sideways the
    /// front camera turns the opposite way to the back one.
    static func angle(orientation: DeviceOrientation, isFront: Bool, portraitAngle: CGFloat) -> CGFloat {
        let turn: CGFloat = switch orientation {
        case .portrait: 0
        case .landscapeLeft: isFront ? 90 : -90
        case .landscapeRight: isFront ? -90 : 90
        }
        return (portraitAngle + turn + 360).truncatingRemainder(dividingBy: 360)
    }

    /// EXIF / `CGImagePropertyOrientation` raw value telling Vision how to read an
    /// unrotated frame that needs `angle`; the front camera is mirrored like its preview.
    static func exifOrientation(angle: CGFloat, isFront: Bool) -> UInt32 {
        switch Int(angle) {
        case 90: isFront ? 5 : 6
        case 180: isFront ? 4 : 3
        case 270: isFront ? 7 : 8
        default: isFront ? 2 : 1
        }
    }
}
