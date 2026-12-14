import XCTest
@testable import CameraAI

/// `FrameMatcher.match` per frame — budget < 0.2 ms per call.
final class FrameMatcherBenchmarks: XCTestCase {
    private static let budget = 0.2

    /// 1, 2 and 5 people spread across the preview.
    private let crowds: [[PoseSnapshot]] = [1, 2, 5].map { count in
        (0..<count).map { index in
            PoseFixtures.person(centerX: 0.15 + 0.7 * CGFloat(index + 1) / CGFloat(count + 1), top: 0.1, height: 0.7)
        }
    }

    func testMeasureEveryModeAndRatio() {
        measureStandard {
            for _ in 0..<20 {
                for persons in crowds {
                    for mode in ShotMode.allCases {
                        for ratio in AspectRatio.allCases {
                            Benchmark.consume(FrameMatcher.match(persons: persons, mode: mode, frame: mode.guideFrame(for: ratio)))
                        }
                    }
                }
            }
        }
    }

    func testBudgetOnePerson() {
        let frame = ShotMode.fullBody.guideFrame(for: .r4_3)
        assertAverage("FrameMatcher.match 1 person", under: Self.budget, iterations: 5_000) {
            Benchmark.consume(FrameMatcher.match(persons: crowds[0], mode: .fullBody, frame: frame))
        }
    }

    func testBudgetTwoPeople() {
        let frame = ShotMode.couple.guideFrame(for: .r16_9)
        assertAverage("FrameMatcher.match 2 people", under: Self.budget, iterations: 5_000) {
            Benchmark.consume(FrameMatcher.match(persons: crowds[1], mode: .couple, frame: frame))
        }
    }

    func testBudgetFivePeople() {
        let frame = ShotMode.group.guideFrame(for: .r1_1)
        assertAverage("FrameMatcher.match 5 people", under: Self.budget, iterations: 5_000) {
            Benchmark.consume(FrameMatcher.match(persons: crowds[2], mode: .group, frame: frame))
        }
    }
}
