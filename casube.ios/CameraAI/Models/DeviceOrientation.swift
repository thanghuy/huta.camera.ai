import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// How the phone is held, as far as the camera cares. The app stays locked to portrait
/// (decision D10): landscape is drawn by rotating the camera layout, and the photo and
/// Vision are told the real orientation.
///
/// "Left" / "right" follow `UIDeviceOrientation`: `landscapeLeft` = the top of the phone
/// on the user's left (home indicator on the right).
enum DeviceOrientation: Equatable {
    case portrait
    case landscapeLeft
    case landscapeRight

    /// `UIDeviceOrientation` raw values (UIKit stays out of this file).
    enum RawValue {
        static let portrait = 1
        static let landscapeLeft = 3
        static let landscapeRight = 4
    }

    /// The orientation after the device reports `rawValue`. Upside down, face up, face
    /// down and unknown keep the current orientation (lying the phone flat on a table
    /// mustn't flip the layout).
    static func resolve(rawValue: Int, current: DeviceOrientation) -> DeviceOrientation {
        switch rawValue {
        case RawValue.portrait: .portrait
        case RawValue.landscapeLeft: .landscapeLeft
        case RawValue.landscapeRight: .landscapeRight
        default: current
        }
    }

    var isLandscape: Bool { self != .portrait }

    /// Clockwise rotation (degrees) that turns the landscape layout upright on the
    /// portrait-locked screen.
    var layoutRotationDegrees: Double {
        switch self {
        case .portrait: 0
        case .landscapeLeft: 90
        case .landscapeRight: -90
        }
    }

    /// `AVCaptureConnection.videoRotationAngle` for an upright photo — and for the preview
    /// layer inside the rotated layout, which must cancel the layout's rotation.
    var captureRotationAngle: CGFloat {
        switch self {
        case .portrait: 90
        case .landscapeLeft: 0
        case .landscapeRight: 180
        }
    }
}
