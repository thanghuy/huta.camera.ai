// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// What the subject should do to fit the guide frame, in SCREEN space
/// (as seen on the preview: `.left` = toward the left edge of the screen).
enum MoveDirection: String, CaseIterable {
    case up, down, left, right
    /// Too small in the frame — come toward the camera.
    case closer
    /// Too large for the frame — step away from the camera.
    case back

    /// up / down / left / right (a single arrow), as opposed to distance changes.
    var isLateral: Bool {
        switch self {
        case .up, .down, .left, .right: true
        case .closer, .back: false
        }
    }
}
