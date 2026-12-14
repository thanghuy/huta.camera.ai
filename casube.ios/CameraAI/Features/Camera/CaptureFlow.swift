import Foundation

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).
// The clock is passed in (`now`, seconds); the store turns effects into UI.

/// The capture state machine: AUTO capture, self-timer, countdown, capture → review,
/// and the two nudges (nobody seen for a while → "lost" sheet; a crowd in a
/// single-person mode → "switch to group" toast).
///
/// Rules (`docs/plan-new-flow-v2.md` GĐ 2 §10, decisions Q7 / D6 / D7):
/// - AUTO on + perfect held for `autoArmDelay` → countdown of 3 s, or the timer's length
///   when a timer is set (D6). Leaving perfect cancels it.
/// - Cancelling an AUTO countdown (or closing the review) blocks AUTO until the
///   subject leaves perfect and fits again (D7) — no instant retakes.
/// - Shutter: during a countdown = cancel; with a timer = timer countdown that ignores
///   the match; otherwise capture now.
/// - Nobody seen for `lostAfter` while aiming → lost sheet; it hides when someone
///   appears. "Retry" restarts the clock, "manual" turns AUTO off and stays quiet
///   until someone is seen again.
/// - ≥ `groupMinPeople` people for `groupSuggestAfter` in another mode → group toast;
///   dismissing it holds until the crowd thins out.
struct CaptureFlow {
    enum Tuning {
        static let autoCountdownSeconds = 3
        /// Perfect must hold this long before AUTO arms (on top of the smoother's hold).
        static let autoArmDelay: TimeInterval = 0.4
        static let lostAfter: TimeInterval = 10
        static let groupSuggestAfter: TimeInterval = 1.5
        static let groupMinPeople = 3
    }

    enum CountdownKind: Equatable {
        /// Started by AUTO: cancelled when the subject leaves perfect.
        case auto
        /// Started by the shutter with a timer set: runs regardless of the match.
        case timer
    }

    struct Countdown: Equatable {
        var kind: CountdownKind
        var endsAt: TimeInterval
        var total: Int

        /// The number shown: total … 1, then 0 when it's time to capture.
        func secondsLeft(at now: TimeInterval) -> Int {
            min(total, max(0, Int((endsAt - now).rounded(.up))))
        }
    }

    enum Phase: Equatable {
        case aiming
        case countdown(Countdown)
        case capturing
        case reviewing
    }

    enum Event {
        case match(MatchResult, now: TimeInterval)
        case shutterTapped(now: TimeInterval)
        case cancelTapped
        case tick(now: TimeInterval)
        case captured
        case captureFailed
        /// The gallery button reopened the last photo.
        case reviewOpened
        case reviewClosed(now: TimeInterval)
        case lostRetry(now: TimeInterval)
        case lostManual
        case suggestAccepted
        case suggestDismissed
        case settingsChanged(autoCapture: Bool, timer: TimerOption)
        case modeChanged(ShotMode)
    }

    enum Effect: Equatable {
        case startCountdown(Countdown)
        case cancelCountdown
        case capture
        case showLost
        case hideLost
        case showSuggestGroup(personCount: Int)
        case hideSuggestGroup
        case setAutoCapture(Bool)
        case setMode(ShotMode)
    }

    private(set) var phase: Phase = .aiming
    private(set) var mode: ShotMode
    private(set) var autoCapture: Bool
    private(set) var timer: TimerOption
    private(set) var isLostShown = false
    private(set) var isSuggestShown = false

    private var perfectSince: TimeInterval?
    /// AUTO is blocked until the subject leaves perfect (D7).
    private var autoBlocked = false
    private var nobodySince: TimeInterval?
    /// After "manual": no lost sheet until someone is seen.
    private var lostSnoozed = false
    private var crowdSince: TimeInterval?
    private var suggestSnoozed = false

    init(mode: ShotMode, autoCapture: Bool = true, timer: TimerOption = .off) {
        self.mode = mode
        self.autoCapture = autoCapture
        self.timer = timer
    }

    var countdown: Countdown? {
        if case .countdown(let countdown) = phase { return countdown }
        return nil
    }

    mutating func handle(_ event: Event) -> [Effect] {
        switch event {
        case .match(let result, let now): return onMatch(result, now: now)
        case .shutterTapped(let now): return onShutter(now: now)
        case .cancelTapped: return cancelCountdown()
        case .tick(let now): return onTick(now: now)
        case .captured:
            guard phase == .capturing else { return [] }
            phase = .reviewing
            return []
        case .captureFailed:
            guard phase == .capturing else { return [] }
            phase = .aiming
            autoBlocked = true
            return []
        case .reviewOpened:
            guard phase == .aiming else { return [] }
            phase = .reviewing
            return hideNudges()
        case .reviewClosed(let now):
            guard phase == .reviewing else { return [] }
            phase = .aiming
            autoBlocked = true
            perfectSince = nil
            nobodySince = now
            crowdSince = nil
            return []
        case .lostRetry(let now):
            nobodySince = now
            return hideLost()
        case .lostManual:
            lostSnoozed = true
            autoCapture = false
            return hideLost() + [.setAutoCapture(false)]
        case .suggestAccepted:
            guard isSuggestShown else { return [] }
            isSuggestShown = false
            return [.hideSuggestGroup, .setMode(.group)] + changeMode(to: .group)
        case .suggestDismissed:
            suggestSnoozed = true
            return hideSuggest()
        case .settingsChanged(let autoCapture, let timer):
            self.autoCapture = autoCapture
            self.timer = timer
            if !autoCapture, countdown?.kind == .auto { return cancelCountdown() }
            return []
        case .modeChanged(let mode):
            return changeMode(to: mode)
        }
    }

    // MARK: - Events

    private mutating func onMatch(_ result: MatchResult, now: TimeInterval) -> [Effect] {
        guard phase == .aiming || countdown != nil else { return [] }
        var effects: [Effect] = []

        if result.state == .perfect {
            perfectSince = perfectSince ?? now
        } else {
            perfectSince = nil
            autoBlocked = false
            if countdown?.kind == .auto { effects += stopCountdown() }
        }

        effects += trackNobody(result, now: now)
        effects += trackCrowd(result, now: now)

        if phase == .aiming, autoCapture, !autoBlocked, !isLostShown,
           let perfectSince, now - perfectSince >= Tuning.autoArmDelay {
            let seconds = timer == .off ? Tuning.autoCountdownSeconds : timer.seconds
            effects += startCountdown(.auto, seconds: seconds, now: now)
        }
        return effects
    }

    private mutating func onShutter(now: TimeInterval) -> [Effect] {
        switch phase {
        case .countdown:
            return cancelCountdown()
        case .aiming where timer != .off:
            return hideNudges() + startCountdown(.timer, seconds: timer.seconds, now: now)
        case .aiming:
            phase = .capturing
            return hideNudges() + [.capture]
        case .capturing, .reviewing:
            return []
        }
    }

    private mutating func onTick(now: TimeInterval) -> [Effect] {
        guard let countdown, now >= countdown.endsAt else { return [] }
        phase = .capturing
        return [.capture]
    }

    // MARK: - Helpers

    private mutating func startCountdown(_ kind: CountdownKind, seconds: Int, now: TimeInterval) -> [Effect] {
        let countdown = Countdown(kind: kind, endsAt: now + TimeInterval(seconds), total: seconds)
        phase = .countdown(countdown)
        return [.startCountdown(countdown)]
    }

    /// The user cancelled (HUỶ, shutter, settings, mode): whatever started it, AUTO
    /// mustn't restart while the subject still fits (D7).
    private mutating func cancelCountdown() -> [Effect] {
        guard countdown != nil else { return [] }
        autoBlocked = true
        return stopCountdown()
    }

    /// The subject left perfect: AUTO may start again as soon as they fit.
    private mutating func stopCountdown() -> [Effect] {
        guard countdown != nil else { return [] }
        phase = .aiming
        return [.cancelCountdown]
    }

    private mutating func changeMode(to mode: ShotMode) -> [Effect] {
        self.mode = mode
        perfectSince = nil
        crowdSince = nil
        var effects: [Effect] = []
        if countdown?.kind == .auto { effects += stopCountdown() }
        if mode == .group { effects += hideSuggest() }
        return effects
    }

    private mutating func trackNobody(_ result: MatchResult, now: TimeInterval) -> [Effect] {
        guard result.personCount == 0 else {
            nobodySince = nil
            lostSnoozed = false
            return hideLost()
        }
        let since = nobodySince ?? now
        nobodySince = since
        guard phase == .aiming, !isLostShown, !lostSnoozed, now - since >= Tuning.lostAfter else { return [] }
        isLostShown = true
        return [.showLost]
    }

    private mutating func trackCrowd(_ result: MatchResult, now: TimeInterval) -> [Effect] {
        guard mode != .group, result.personCount >= Tuning.groupMinPeople else {
            crowdSince = nil
            suggestSnoozed = false
            return hideSuggest()
        }
        let since = crowdSince ?? now
        crowdSince = since
        guard phase == .aiming, !isSuggestShown, !suggestSnoozed, now - since >= Tuning.groupSuggestAfter else { return [] }
        isSuggestShown = true
        return [.showSuggestGroup(personCount: result.personCount)]
    }

    private mutating func hideLost() -> [Effect] {
        guard isLostShown else { return [] }
        isLostShown = false
        return [.hideLost]
    }

    private mutating func hideSuggest() -> [Effect] {
        guard isSuggestShown else { return [] }
        isSuggestShown = false
        return [.hideSuggestGroup]
    }

    private mutating func hideNudges() -> [Effect] {
        hideLost() + hideSuggest()
    }
}
