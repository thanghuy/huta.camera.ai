// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
import CoreGraphics


/// One frame's verdict: how well the subject fits the guide frame.
struct MatchResult: Equatable {
    var state: MatchState
    /// 0…100, the number shown in the status pill.
    var percent: Int
    /// The single most useful correction, or nil when nothing to fix / nobody seen.
    var direction: MoveDirection?
    /// Prominent people in the preview — about as big as the biggest one, so strangers in
    /// the background don't count (drives the group suggestion and the mask).
    var personCount: Int
    /// The prominent people with stable ids and smoothed boxes, the scored ones flagged:
    /// what the camera outlines so the user can see who it is looking at.
    var people: [TrackedPerson] = []
    /// The photo's edge cuts a scored person badly (see `CutIssue`). While set, the match
    /// can't reach `perfect`, so AUTO doesn't fire on a fit that makes an ugly crop.
    var cut: CutIssue?

    static let empty = MatchResult(state: .none, percent: 0, direction: nil, personCount: 0)
}
