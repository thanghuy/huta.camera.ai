import Foundation

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).

/// Steadies the per-frame matcher output so the UI doesn't flicker:
/// - percent is an exponential moving average;
/// - perfect is entered at ≥ 90 and only left below 85 (hysteresis);
/// - a new state must persist for `minStateDuration` before it is shown;
/// - a new arrow must persist for `minDirectionDuration` before it replaces the shown one
///   (frames with no arrow keep it).
/// Person count and people always come from the latest frame.
struct MatchSmoother {
    enum Tuning {
        /// Weight of the newest frame in the moving average.
        static let alpha = 0.35
        static let enterPerfect = 90.0
        static let exitPerfect = 85.0
        static let farBelow = 50.0
        static let minStateDuration: TimeInterval = 0.3
        static let minDirectionDuration: TimeInterval = 0.3
    }

    private(set) var current: MatchResult = .empty
    private var average: Double?
    private var pending: (state: MatchState, since: TimeInterval)?
    private var shownDirection: MoveDirection?
    private var pendingDirection: (direction: MoveDirection, since: TimeInterval)?

    mutating func feed(_ result: MatchResult, now: TimeInterval) -> MatchResult {
        // A `none` frame doesn't move the average: while the previous state is still
        // shown (the 0.3 s hold), its percent stays put.
        if result.state != .none {
            average = average.map { $0 + Tuning.alpha * (Double(result.percent) - $0) } ?? Double(result.percent)
        }
        let percent = average ?? 0

        let candidate = state(for: percent, raw: result.state)
        var shown = current.state
        if candidate == current.state {
            pending = nil
        } else if let pending, pending.state == candidate {
            if now - pending.since >= Tuning.minStateDuration {
                shown = candidate
                self.pending = nil
            }
        } else {
            pending = (candidate, now)
        }

        // Nobody, and already showing nobody: the next person starts a fresh average.
        if shown == .none, result.state == .none { average = nil }
        let arrow = steadyDirection(shown: shown, latest: result.direction, now: now)
        current = MatchResult(
            state: shown,
            percent: shown == .none ? 0 : Int(min(max(percent, 0), 100).rounded()),
            direction: arrow,
            personCount: result.personCount,
            people: result.people,
            cut: result.cut
        )
        return current
    }

    mutating func reset() {
        current = .empty
        average = nil
        pending = nil
        shownDirection = nil
        pendingDirection = nil
    }

    /// The arrow to show: none while perfect or nobody; otherwise the last steady one.
    private mutating func steadyDirection(shown: MatchState, latest: MoveDirection?, now: TimeInterval) -> MoveDirection? {
        guard shown != .none, shown != .perfect else {
            shownDirection = nil
            pendingDirection = nil
            return nil
        }
        guard let latest else { return shownDirection }
        if shownDirection == nil || latest == shownDirection {
            shownDirection = latest
            pendingDirection = nil
        } else if let pendingDirection, pendingDirection.direction == latest {
            if now - pendingDirection.since >= Tuning.minDirectionDuration {
                shownDirection = latest
                self.pendingDirection = nil
            }
        } else {
            pendingDirection = (latest, now)
        }
        return shownDirection
    }

    private func state(for percent: Double, raw: MatchState) -> MatchState {
        guard raw != .none else { return .none }
        let perfectFrom = current.state == .perfect ? Tuning.exitPerfect : Tuning.enterPerfect
        if percent >= perfectFrom { return .perfect }
        return percent < Tuning.farBelow ? .far : .close
    }
}
