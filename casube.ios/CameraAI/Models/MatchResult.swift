// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
import CoreGraphics


/// One frame's verdict: how well the subject fits the guide frame.
struct MatchResult: Equatable {
    var state: MatchState
    /// 0…100, the number shown in the status pill.
    var percent: Int
    /// The single most useful correction, or nil when nothing to fix / nobody seen.
    var direction: MoveDirection?
    /// People detected anywhere in the preview (drives the group suggestion).
    var personCount: Int
    /// A loose box around each detected person, preview space: what the camera outlines
    /// so the user can see who it is looking at.
    var people: [CGRect] = []

    static let empty = MatchResult(state: .none, percent: 0, direction: nil, personCount: 0)
}
