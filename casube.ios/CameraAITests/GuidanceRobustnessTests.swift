import XCTest
@testable import CameraAI

/// Garbage in must never trap: Vision, the preview mapping or the sensors can hand over
/// NaN, infinity or empty boxes, and `Int(.nan)` or an out-of-range index would crash the app.
final class GuidanceRobustnessTests: XCTestCase {
    private let bad: [CGFloat] = [.nan, .infinity, -.infinity, 0, -1, 1e30]

    private func assertSane(_ result: MatchResult, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue((0...100).contains(result.percent), "percent \(result.percent)", file: file, line: line)
    }

    func testScoreSurvivesDegenerateBoxes() {
        let good = CGRect(x: 0.2, y: 0.1, width: 0.5, height: 0.8)
        for a in bad {
            for b in bad {
                let weird = CGRect(x: a, y: b, width: a, height: b)
                assertSane(FrameMatcher.score(subject: weird, frame: good, personCount: 1))
                assertSane(FrameMatcher.score(subject: good, frame: weird, personCount: 1))
                assertSane(FrameMatcher.score(subject: weird, frame: weird, personCount: 1))
            }
        }
    }

    func testMatchSurvivesNonFiniteJoints() {
        for value in bad {
            var pose = PoseFixtures.person()
            for joint in PoseJoint.allCases { pose.points[joint] = CGPoint(x: value, y: value) }
            for mode in ShotMode.allCases {
                let result = FrameMatcher.match(persons: [pose, PoseFixtures.person()], mode: mode, frame: GuideFrame(percentLeft: 10, top: 10, width: 80, height: 80))
                assertSane(result)
            }
        }
    }

    func testMatchSurvivesAZeroSizedFrame() {
        let result = FrameMatcher.match(persons: [PoseFixtures.person()], mode: .fullBody, frame: GuideFrame(percentLeft: 0, top: 0, width: 0, height: 0))
        assertSane(result)
    }

    func testSmootherSurvivesAnyPercent() {
        var smoother = MatchSmoother()
        for (i, percent) in [Int.max, 0, 100, -5, 500, Int.min].enumerated() {
            let result = smoother.feed(MatchResult(state: .close, percent: percent, direction: nil, personCount: 1), now: Double(i))
            assertSane(result)
        }
    }

    func testCheckerAndAdvisorSurviveNonFiniteInput() {
        for value in bad {
            let box = CGRect(x: value, y: value, width: value, height: value)
            for coverage in [BodyCoverage.fullBody, .halfBody, .headAndShoulders] {
                _ = CutChecker.issue(visible: [:], subject: box, coverage: coverage)
                _ = CutChecker.issue(visible: [.leftKnee: CGPoint(x: value, y: value)], subject: box, coverage: coverage)
                _ = TiltAdvisor.advise(rollDegrees: Double(value), pitchDegrees: Double(value), coverage: coverage)
            }
            _ = TiltAdvisor.advise(rollDegrees: Double(value), pitchDegrees: Double(value), coverage: nil)
        }
    }

    func testTrackerSurvivesEmptyAndRepeatedFrames() {
        var tracker = PersonTracker()
        for t in 0..<20 {
            let observations = t.isMultiple(of: 3) ? [] : FrameMatcher.observations(of: [PoseFixtures.person(), PoseFixtures.person(centerX: 0.2)], coverage: .fullBody)
            for mode in ShotMode.allCases { _ = tracker.update(observations, for: mode, now: Double(t) * 0.1) }
        }
    }
}
