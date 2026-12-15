import XCTest
@testable import CameraAI

/// `ModeCarouselGeometry.snappedOrigin` runs on every scroll update (the middle item drives
/// the gold highlight) — budget < 0.01 ms for 20 items.
final class ModeCarouselGeometryBenchmarks: XCTestCase {
    func testBudgetSnapTwentyItems() {
        let spans = (0..<20).map { index in
            ModeCarouselGeometry.Span(start: CGFloat(index) * 108, length: 100)
        }
        var offset: CGFloat = 0
        assertAverage("ModeCarouselGeometry snap, 20 items", under: 0.01, iterations: 50_000) {
            offset = (offset + 7).truncatingRemainder(dividingBy: 2000)
            Benchmark.consume(ModeCarouselGeometry.snappedOrigin(proposed: offset, viewport: 390, spans: spans))
        }
    }
}
