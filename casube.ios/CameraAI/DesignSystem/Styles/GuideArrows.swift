// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports.

/// Arrows drawn around the guide frame.
enum GuideArrows: Equatable {
    case none
    /// Four arrows pointing into the frame from its edges ("come closer").
    case inward
    /// One bobbing arrow toward where the subject should move.
    case single(MoveDirection)
}
