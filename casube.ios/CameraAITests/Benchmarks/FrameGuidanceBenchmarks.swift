import XCTest
@testable import CameraAI

/// The per-frame guidance chain after the matcher — `MatchSmoother`, `LightMeter` and
/// `CaptureFlow` — over a 10 000-frame synthetic session. Budget < 0.05 ms per frame.
final class FrameGuidanceBenchmarks: XCTestCase {
    private static let frameCount = 10_000
    private static let frameInterval = 0.12

    /// A session that walks through every state: nobody, far, close, perfect (long enough
    /// to auto-capture), a crowd, and dark stretches.
    private let frames: [(result: MatchResult, brightness: Double?)] = (0..<FrameGuidanceBenchmarks.frameCount).map { index in
        let phase = index % 400
        let result: MatchResult
        switch phase {
        case ..<60: result = .empty
        case ..<120: result = MatchResult(state: .far, percent: 30 + phase % 10, direction: .closer, personCount: 1)
        case ..<200: result = MatchResult(state: .close, percent: 70 + phase % 10, direction: .left, personCount: 1)
        case ..<320: result = MatchResult(state: .perfect, percent: 92 + phase % 5, direction: nil, personCount: 1)
        default: result = MatchResult(state: .close, percent: 60, direction: .back, personCount: 3 + phase % 2)
        }
        let brightness: Double? = index % 7 == 0 ? nil : (index / 1_000 % 3 == 0 ? -2.5 : 1.5)
        return (result, brightness)
    }

    private func runSession() {
        var smoother = MatchSmoother()
        var meter = LightMeter()
        var flow = CaptureFlow(mode: .halfBody)
        for (index, frame) in frames.enumerated() {
            let now = Double(index) * Self.frameInterval
            let shown = smoother.feed(frame.result, now: now)
            Benchmark.consume(meter.feed(brightness: frame.brightness, now: now))
            var effects = flow.handle(.match(shown, now: now))
            effects += flow.handle(.tick(now: now))
            // Close the loop like the store does, so the session keeps capturing.
            if effects.contains(.capture) {
                _ = flow.handle(.captured)
                _ = flow.handle(.reviewClosed(now: now))
            }
            if effects.contains(.showLost) { _ = flow.handle(.lostRetry(now: now)) }
            if effects.contains(where: { if case .showSuggestGroup = $0 { true } else { false } }) {
                _ = flow.handle(.suggestDismissed)
            }
        }
    }

    func testMeasureSession() {
        measureStandard { runSession() }
    }

    func testBudgetPerFrame() {
        let runs = 5
        assertAverage("Guidance chain per frame", under: 0.05, iterations: runs, operationsPerIteration: Self.frameCount) {
            runSession()
        }
    }

    /// Guards the synthetic session itself: it must actually exercise capture and the nudges.
    func testSessionCoversEveryPath() {
        var smoother = MatchSmoother()
        var flow = CaptureFlow(mode: .halfBody)
        var seen = Set<String>()
        for (index, frame) in frames.prefix(2_000).enumerated() {
            let now = Double(index) * Self.frameInterval
            var effects = flow.handle(.match(smoother.feed(frame.result, now: now), now: now))
            effects += flow.handle(.tick(now: now))
            for effect in effects { seen.insert(String(describing: effect).components(separatedBy: "(").first ?? "") }
            if effects.contains(.capture) {
                _ = flow.handle(.captured)
                _ = flow.handle(.reviewClosed(now: now))
            }
        }
        XCTAssertTrue(seen.isSuperset(of: ["startCountdown", "capture", "showSuggestGroup", "hideSuggestGroup"]), "\(seen)")
    }
}
