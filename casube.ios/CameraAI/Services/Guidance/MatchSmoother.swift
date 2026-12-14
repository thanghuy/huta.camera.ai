import Foundation

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).

/// Steadies the per-frame matcher output so the UI doesn't flicker:
/// - percent is an exponential moving average;
/// - perfect is entered at ≥ 90 and only left below 85 (hysteresis);
/// - a new state must persist for `minStateDuration` before it is shown.
/// Direction and person count always come from the latest frame.
struct MatchSmoother {
    enum Tuning {
        /// Weight of the newest frame in the moving average.
        static let alpha = 0.35
        static let enterPerfect = 90.0
        static let exitPerfect = 85.0
        static let farBelow = 50.0
        static let minStateDuration: TimeInterval = 0.3
    }

    private(set) var current: MatchResult = .empty
    private var average: Double?
    private var pending: (state: MatchState, since: TimeInterval)?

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
        current = MatchResult(
            state: shown,
            percent: shown == .none ? 0 : Int(percent.rounded()),
            direction: shown == .perfect ? nil : result.direction,
            personCount: result.personCount,
            people: result.people
        )
        return current
    }

    mutating func reset() {
        current = .empty
        average = nil
        pending = nil
    }

    private func state(for percent: Double, raw: MatchState) -> MatchState {
        guard raw != .none else { return .none }
        let perfectFrom = current.state == .perfect ? Tuning.exitPerfect : Tuning.enterPerfect
        if percent >= perfectFrom { return .perfect }
        return percent < Tuning.farBelow ? .far : .close
    }
}
