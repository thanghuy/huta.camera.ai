import XCTest
@testable import CameraAI

final class MatchSmootherTests: XCTestCase {
    private func result(_ state: MatchState, _ percent: Int, _ direction: MoveDirection? = nil, people: Int = 1) -> MatchResult {
        MatchResult(state: state, percent: percent, direction: direction, personCount: people)
    }

    /// Feeds the same result every 0.1 s from `from` to `to` (inclusive) and returns the last output.
    @discardableResult
    private func feed(_ smoother: inout MatchSmoother, _ result: MatchResult, from: Double, to: Double) -> MatchResult {
        var out = MatchResult.empty
        var t = from
        while t <= to + 0.0001 {
            out = smoother.feed(result, now: t)
            t += 0.1
        }
        return out
    }

    func testNewStateWaitsForTheHold() {
        var smoother = MatchSmoother()
        XCTAssertEqual(smoother.feed(result(.perfect, 95), now: 0).state, .none)
        XCTAssertEqual(smoother.feed(result(.perfect, 95), now: 0.2).state, .none)
        let shown = smoother.feed(result(.perfect, 95), now: 0.3)
        XCTAssertEqual(shown.state, .perfect)
        XCTAssertEqual(shown.percent, 95)
        XCTAssertNil(shown.direction)
    }

    func testOneOddFrameDoesNotFlicker() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.perfect, 96), from: 0, to: 1)
        XCTAssertEqual(smoother.feed(result(.far, 30, .closer), now: 1.1).state, .perfect)
        XCTAssertEqual(feed(&smoother, result(.perfect, 96), from: 1.2, to: 1.5).state, .perfect)
    }

    func testPerfectHasHysteresis() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.perfect, 92), from: 0, to: 1)
        // 87 is below the entry (90) but above the exit (85): stays perfect.
        XCTAssertEqual(feed(&smoother, result(.close, 87, .left), from: 1.1, to: 3).state, .perfect)
        // Below 85 for long enough: drops to close.
        let dropped = feed(&smoother, result(.close, 70, .left), from: 3.1, to: 5)
        XCTAssertEqual(dropped.state, .close)
        XCTAssertEqual(dropped.direction, .left)
        // Back to 87 from close: not enough to re-enter perfect.
        XCTAssertEqual(feed(&smoother, result(.close, 87, .left), from: 5.1, to: 8).state, .close)
    }

    func testPercentIsAMovingAverage() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.close, 60), from: 0, to: 1)
        let out = smoother.feed(result(.close, 80), now: 1.1)
        XCTAssertEqual(out.percent, 67) // 60 + 0.35 × 20
    }

    func testLosingTheSubjectWaitsThenClears() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.close, 70, .up), from: 0, to: 1)
        let held = smoother.feed(.empty, now: 1.1)
        XCTAssertEqual(held.state, .close)
        XCTAssertEqual(held.percent, 70)
        let cleared = feed(&smoother, .empty, from: 1.2, to: 1.5)
        XCTAssertEqual(cleared, .empty)
        // The next person starts a fresh average.
        feed(&smoother, result(.far, 20, .closer), from: 1.6, to: 2.5)
        XCTAssertEqual(smoother.current.percent, 20)
    }

    func testCountFollowsTheLatestFrameButTheArrowWaits() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.close, 70, .left), from: 0, to: 1)
        let out = smoother.feed(result(.close, 70, .down, people: 4), now: 1.1)
        XCTAssertEqual(out.direction, .left)
        XCTAssertEqual(out.personCount, 4)
        XCTAssertEqual(feed(&smoother, result(.close, 70, .down), from: 1.2, to: 1.4).direction, .down)
    }

    func testOneOddArrowDoesNotFlicker() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.close, 70, .left), from: 0, to: 1)
        XCTAssertEqual(smoother.feed(result(.close, 70, .right), now: 1.1).direction, .left)
        XCTAssertEqual(smoother.feed(result(.close, 70, .up), now: 1.2).direction, .left)
        XCTAssertEqual(feed(&smoother, result(.close, 70, .left), from: 1.3, to: 2).direction, .left)
    }

    func testFramesWithoutAnArrowKeepTheShownOne() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.close, 70, .left), from: 0, to: 1)
        // A raw perfect frame (no arrow) that the average doesn't turn into perfect yet.
        let out = smoother.feed(result(.perfect, 92), now: 1.1)
        XCTAssertEqual(out.state, .close)
        XCTAssertEqual(out.direction, .left)
    }

    func testReset() {
        var smoother = MatchSmoother()
        feed(&smoother, result(.perfect, 95), from: 0, to: 1)
        smoother.reset()
        XCTAssertEqual(smoother.current, .empty)
        XCTAssertEqual(smoother.feed(result(.perfect, 95), now: 1.1).state, .none)
    }
}
