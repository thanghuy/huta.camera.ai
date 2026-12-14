import XCTest
@testable import CameraAI

/// Buffer → preview mapping of a whole frame (5 people × 18 joints) — budget < 0.05 ms.
final class PreviewMappingBenchmarks: XCTestCase {
    private let people = (0..<5).map { PoseFixtures.person(centerX: 0.1 + 0.2 * CGFloat($0), height: 0.5) }
    private let mapping = PreviewMapping(ratio: .r16_9, mirrored: true)

    func testMeasureFrames() {
        measureStandard {
            for _ in 0..<2_000 {
                Benchmark.consume(mapping.map(people))
            }
        }
    }

    func testBudgetPerFrame() {
        assertAverage("PreviewMapping 5 people", under: 0.05, iterations: 10_000) {
            Benchmark.consume(mapping.map(people))
        }
    }
}
