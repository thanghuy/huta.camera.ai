// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// A bad crop of the person by the edge of the photo: a fit that scores well but still makes
/// an ugly picture. Listed by priority — when several apply, the first one is reported.
enum CutIssue: String, CaseIterable, Equatable {
    /// The top edge touches or slices the head.
    case headClipped
    /// Full body, but the bottom edge touches or slices the feet.
    case feetClipped
    /// The bottom edge sits right on a knee or an elbow — photography guides advise cutting
    /// between joints, not at them.
    case jointAtBottomEdge

    /// How the subject moves (in screen space, like `MoveDirection`) to fix the crop.
    var direction: MoveDirection {
        switch self {
        case .headClipped, .jointAtBottomEdge: .down
        case .feetClipped: .up
        }
    }
}
