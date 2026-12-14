import XCTest
@testable import CameraAI

final class CaptureFlowTests: XCTestCase {
    private let perfect = MatchResult(state: .perfect, percent: 95, direction: nil, personCount: 1)
    private let close = MatchResult(state: .close, percent: 70, direction: .left, personCount: 1)
    private let nobody = MatchResult.empty

    private func crowd(_ count: Int) -> MatchResult {
        MatchResult(state: .close, percent: 60, direction: .back, personCount: count)
    }

    /// Feeds `result` every 0.1 s over [from, to] and collects every effect.
    @discardableResult
    private func feed(_ flow: inout CaptureFlow, _ result: MatchResult, from: Double, to: Double) -> [CaptureFlow.Effect] {
        var effects: [CaptureFlow.Effect] = []
        // Decimal steps (t = n / 10) so times read like the literals in the tests.
        for tenth in Int((from * 10).rounded())...Int((to * 10).rounded()) {
            let t = Double(tenth) / 10
            effects += flow.handle(.match(result, now: t))
            effects += flow.handle(.tick(now: t))
        }
        return effects
    }

    /// Asserts the effects are exactly one countdown start of this kind and length,
    /// ending `total` seconds after about `startedAt`.
    private func assertStarts(
        _ effects: [CaptureFlow.Effect], _ kind: CaptureFlow.CountdownKind, total: Int = 3, startedAt: Double,
        accuracy: Double = 0.001, file: StaticString = #filePath, line: UInt = #line
    ) {
        guard effects.count == 1, case .startCountdown(let countdown) = effects[0] else {
            return XCTFail("expected one countdown start, got \(effects)", file: file, line: line)
        }
        XCTAssertEqual(countdown.kind, kind, file: file, line: line)
        XCTAssertEqual(countdown.total, total, file: file, line: line)
        XCTAssertEqual(countdown.endsAt, startedAt + Double(total), accuracy: accuracy, file: file, line: line)
    }

    // MARK: AUTO

    func testPerfectHeldStartsAutoCountdownThenCaptures() {
        var flow = CaptureFlow(mode: .fullBody)
        XCTAssertEqual(feed(&flow, perfect, from: 0, to: 0.3), [])
        assertStarts(flow.handle(.match(perfect, now: 0.4)), .auto, startedAt: 0.4)
        XCTAssertEqual(flow.countdown?.secondsLeft(at: 0.4), 3)
        XCTAssertEqual(flow.countdown?.secondsLeft(at: 2.5), 1)
        XCTAssertEqual(flow.handle(.tick(now: 3.3)), [])
        XCTAssertEqual(flow.handle(.tick(now: 3.4)), [.capture])
        XCTAssertEqual(flow.phase, .capturing)
        _ = flow.handle(.captured)
        XCTAssertEqual(flow.phase, .reviewing)
    }

    func testAutoOffNeverStartsACountdown() {
        var flow = CaptureFlow(mode: .fullBody, autoCapture: false)
        XCTAssertEqual(feed(&flow, perfect, from: 0, to: 5), [])
        XCTAssertEqual(flow.phase, .aiming)
    }

    func testAutoWithATimerUsesTheTimerLength() {
        var flow = CaptureFlow(mode: .fullBody, timer: .tenSeconds)
        assertStarts(feed(&flow, perfect, from: 0, to: 0.5), .auto, total: 10, startedAt: 0.4)
    }

    func testLeavingPerfectCancelsTheAutoCountdown() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, perfect, from: 0, to: 1)
        XCTAssertNotNil(flow.countdown)
        XCTAssertEqual(flow.handle(.match(close, now: 1.1)), [.cancelCountdown])
        XCTAssertEqual(flow.phase, .aiming)
        // Fitting again re-arms AUTO.
        assertStarts(feed(&flow, perfect, from: 1.2, to: 1.7), .auto, startedAt: 1.6)
    }

    func testCancelBlocksAutoUntilTheSubjectLeavesPerfect() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, perfect, from: 0, to: 1)
        XCTAssertEqual(flow.handle(.cancelTapped), [.cancelCountdown])
        XCTAssertEqual(feed(&flow, perfect, from: 1.1, to: 5), [], "D7: no restart while still perfect")
        feed(&flow, close, from: 5.1, to: 5.2)
        assertStarts(feed(&flow, perfect, from: 5.3, to: 6), .auto, startedAt: 5.7)
    }

    func testShutterDuringCountdownCancels() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, perfect, from: 0, to: 1)
        XCTAssertEqual(flow.handle(.shutterTapped(now: 1.1)), [.cancelCountdown])
        XCTAssertEqual(flow.phase, .aiming)
    }

    func testClosingReviewDoesNotRetakeStraightAway() {
        var flow = CaptureFlow(mode: .fullBody)
        XCTAssertTrue(feed(&flow, perfect, from: 0, to: 3.6).contains(.capture))
        _ = flow.handle(.captured)
        _ = flow.handle(.reviewClosed(now: 10))
        XCTAssertEqual(feed(&flow, perfect, from: 10, to: 15), [])
        feed(&flow, close, from: 15.1, to: 15.1)
        XCTAssertFalse(feed(&flow, perfect, from: 15.2, to: 16).isEmpty)
    }

    func testTurningAutoOffCancelsItsCountdown() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, perfect, from: 0, to: 1)
        XCTAssertEqual(flow.handle(.settingsChanged(autoCapture: false, timer: .off)), [.cancelCountdown])
        XCTAssertFalse(flow.autoCapture)
    }

    func testChangingModeRestartsAuto() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, perfect, from: 0, to: 1)
        XCTAssertEqual(flow.handle(.modeChanged(.halfBody)), [.cancelCountdown])
        XCTAssertEqual(flow.mode, .halfBody)
        // Fits the new mode too: AUTO arms again after the usual delay (±1 frame of rounding).
        assertStarts(feed(&flow, perfect, from: 1.1, to: 1.6), .auto, startedAt: 1.55, accuracy: 0.06)
    }

    // MARK: Shutter & timer

    func testShutterWithoutTimerCapturesNow() {
        var flow = CaptureFlow(mode: .fullBody, autoCapture: false)
        XCTAssertEqual(flow.handle(.shutterTapped(now: 0)), [.capture])
        XCTAssertEqual(flow.phase, .capturing)
        XCTAssertEqual(flow.handle(.shutterTapped(now: 0.1)), [], "no double capture")
    }

    func testTimerCountdownIgnoresTheMatch() {
        var flow = CaptureFlow(mode: .fullBody, autoCapture: false, timer: .threeSeconds)
        assertStarts(flow.handle(.shutterTapped(now: 0)), .timer, startedAt: 0)
        XCTAssertEqual(feed(&flow, nobody, from: 0.1, to: 2.9), [])
        XCTAssertEqual(flow.handle(.tick(now: 3)), [.capture])
    }

    func testFailedCaptureReturnsToAiming() {
        var flow = CaptureFlow(mode: .fullBody, autoCapture: false)
        _ = flow.handle(.shutterTapped(now: 0))
        _ = flow.handle(.captureFailed)
        XCTAssertEqual(flow.phase, .aiming)
    }

    func testGalleryOpensAndClosesReview() {
        var flow = CaptureFlow(mode: .fullBody)
        _ = flow.handle(.reviewOpened)
        XCTAssertEqual(flow.phase, .reviewing)
        XCTAssertEqual(feed(&flow, perfect, from: 0, to: 2), [], "camera is idle behind the review")
        _ = flow.handle(.reviewClosed(now: 2))
        XCTAssertEqual(flow.phase, .aiming)
    }

    // MARK: Lost

    func testNobodyForTenSecondsShowsTheLostSheet() {
        var flow = CaptureFlow(mode: .fullBody)
        XCTAssertEqual(feed(&flow, nobody, from: 0, to: 9.9), [])
        XCTAssertEqual(flow.handle(.match(nobody, now: 10)), [.showLost])
        XCTAssertTrue(flow.isLostShown)
        XCTAssertEqual(feed(&flow, nobody, from: 10.1, to: 30), [], "shown once")
        XCTAssertEqual(flow.handle(.match(close, now: 30.1)), [.hideLost])
    }

    func testRetryRestartsTheClock() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, nobody, from: 0, to: 10)
        XCTAssertEqual(flow.handle(.lostRetry(now: 10.5)), [.hideLost])
        XCTAssertEqual(feed(&flow, nobody, from: 10.6, to: 20.4), [])
        XCTAssertEqual(flow.handle(.match(nobody, now: 20.5)), [.showLost])
    }

    func testManualTurnsAutoOffAndStaysQuietUntilSomeoneIsSeen() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, nobody, from: 0, to: 10)
        XCTAssertEqual(flow.handle(.lostManual), [.hideLost, .setAutoCapture(false)])
        XCTAssertFalse(flow.autoCapture)
        XCTAssertEqual(feed(&flow, nobody, from: 10.1, to: 40), [])
        feed(&flow, close, from: 40.1, to: 40.1)
        XCTAssertEqual(feed(&flow, nobody, from: 40.2, to: 50.5), [.showLost])
    }

    func testSomeoneInViewKeepsTheSheetAway() {
        var flow = CaptureFlow(mode: .couple)
        // One person in couple mode: state none but somebody is there.
        let alone = MatchResult(state: .none, percent: 0, direction: nil, personCount: 1)
        XCTAssertEqual(feed(&flow, alone, from: 0, to: 20), [])
    }

    func testNoLostSheetDuringATimerCountdown() {
        var flow = CaptureFlow(mode: .fullBody, autoCapture: false, timer: .tenSeconds)
        feed(&flow, nobody, from: 0, to: 9)
        _ = flow.handle(.shutterTapped(now: 9))
        XCTAssertEqual(feed(&flow, nobody, from: 9.1, to: 18.9), [])
    }

    // MARK: Group suggestion

    func testCrowdInASingleModeSuggestsGroup() {
        var flow = CaptureFlow(mode: .halfBody)
        XCTAssertEqual(feed(&flow, crowd(3), from: 0, to: 1.4), [])
        XCTAssertEqual(flow.handle(.match(crowd(4), now: 1.5)), [.showSuggestGroup(personCount: 4)])
        XCTAssertEqual(flow.handle(.suggestAccepted), [.hideSuggestGroup, .setMode(.group)])
        XCTAssertEqual(flow.mode, .group)
        XCTAssertEqual(feed(&flow, crowd(4), from: 1.6, to: 5), [], "already in group mode")
    }

    func testDismissedSuggestionWaitsForTheCrowdToThin() {
        var flow = CaptureFlow(mode: .couple)
        feed(&flow, crowd(3), from: 0, to: 1.5)
        XCTAssertEqual(flow.handle(.suggestDismissed), [.hideSuggestGroup])
        XCTAssertEqual(feed(&flow, crowd(3), from: 1.6, to: 10), [])
        feed(&flow, crowd(2), from: 10.1, to: 10.1)
        XCTAssertEqual(feed(&flow, crowd(3), from: 10.2, to: 12), [.showSuggestGroup(personCount: 3)])
    }

    func testSuggestionHidesWhenTheCrowdLeaves() {
        var flow = CaptureFlow(mode: .fullBody)
        feed(&flow, crowd(3), from: 0, to: 1.5)
        XCTAssertEqual(flow.handle(.match(close, now: 1.6)), [.hideSuggestGroup])
    }

    func testShutterHidesTheNudges() {
        var flow = CaptureFlow(mode: .fullBody, autoCapture: false)
        feed(&flow, crowd(3), from: 0, to: 1.5)
        XCTAssertEqual(flow.handle(.shutterTapped(now: 1.6)), [.hideSuggestGroup, .capture])
    }

    func testCountdownNumbers() {
        let countdown = CaptureFlow.Countdown(kind: .timer, endsAt: 10, total: 3)
        XCTAssertEqual(countdown.secondsLeft(at: 6), 3, "clamped to total")
        XCTAssertEqual(countdown.secondsLeft(at: 7.01), 3)
        XCTAssertEqual(countdown.secondsLeft(at: 8), 2)
        XCTAssertEqual(countdown.secondsLeft(at: 9.99), 1)
        XCTAssertEqual(countdown.secondsLeft(at: 10), 0)
        XCTAssertEqual(countdown.secondsLeft(at: 11), 0)
    }
}
