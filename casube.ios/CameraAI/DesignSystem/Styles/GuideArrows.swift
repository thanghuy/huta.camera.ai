// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports.

/// Arrows drawn around the guide frame.
enum GuideArrows: Equatable {
    case none
    /// Four arrows just inside the frame, pointing at its edges ("come closer": fill the frame).
    case inward
    /// One bobbing arrow toward where the subject should move.
    case single(MoveDirection)
}
