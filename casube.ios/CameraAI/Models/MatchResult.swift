// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// One frame's verdict: how well the subject fits the guide frame.
struct MatchResult: Equatable {
    var state: MatchState
    /// 0…100, the number shown in the status pill.
    var percent: Int
    /// The single most useful correction, or nil when nothing to fix / nobody seen.
    var direction: MoveDirection?
    /// People detected anywhere in the preview (drives the group suggestion).
    var personCount: Int

    static let empty = MatchResult(state: .none, percent: 0, direction: nil, personCount: 0)
}
