import XCTest
@testable import CameraAI

/// `ShotMode.guideFrame` (spec lookup + `GuideFrameBuilder`) — budget < 0.01 ms per call, far below
/// `FrameMatcher.match`, so it is safe to call on a configure or a view update.
final class GuideFrameBuilderBenchmarks: XCTestCase {
    private static let budget = 0.01

    func testMeasureEveryModeRatioAndOrientation() {
        measureStandard {
            for _ in 0..<200 {
                for mode in ShotMode.allCases {
                    for ratio in AspectRatio.allCases {
                        for isLandscape in [false, true] {
                            Benchmark.consume(mode.guideFrame(for: ratio, isLandscape: isLandscape))
                        }
                    }
                }
            }
        }
    }

    func testBudgetOneFrame() {
        assertAverage("ShotMode.guideFrame sideways", under: Self.budget, iterations: 50_000) {
            Benchmark.consume(ShotMode.group.guideFrame(for: .r4_3, isLandscape: true))
        }
    }
}
