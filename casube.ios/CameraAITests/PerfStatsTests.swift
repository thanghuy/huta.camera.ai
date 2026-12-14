import XCTest
@testable import CameraAI

final class PerfStatsTests: XCTestCase {
    func testEmptyStatsAreZero() {
        let stats = PerfStats()
        XCTAssertEqual(stats.averageMilliseconds, 0)
        XCTAssertEqual(stats.p95Milliseconds, 0)
        XCTAssertEqual(stats.detectionsPerSecond(now: 10), 0)
    }

    func testAverageAndP95() {
        var stats = PerfStats()
        for ms in 1...100 { stats.record(milliseconds: Double(ms), now: 0) }
        XCTAssertEqual(stats.averageMilliseconds, 50.5, accuracy: 1e-9)
        XCTAssertEqual(stats.p95Milliseconds, 95)
    }

    func testKeepsOnlyTheLastWindow() {
        var stats = PerfStats()
        for _ in 0..<PerfStats.window { stats.record(milliseconds: 100, now: 0) }
        for _ in 0..<PerfStats.window { stats.record(milliseconds: 10, now: 0) }
        XCTAssertEqual(stats.sampleCount, PerfStats.window)
        XCTAssertEqual(stats.averageMilliseconds, 10, accuracy: 1e-9)
    }

    func testDetectionsPerSecondCountsTheLastSecond() {
        var stats = PerfStats()
        for i in 0..<20 { stats.record(milliseconds: 5, now: Double(i) * 0.125) }
        // Last run at 2.375; runs within 1 s of 2.4: 1.5 … 2.375 → 8.
        XCTAssertEqual(stats.detectionsPerSecond(now: 2.4), 8)
        XCTAssertEqual(stats.detectionsPerSecond(now: 10), 0)
    }

    func testDroppedFrames() {
        var stats = PerfStats()
        stats.recordDroppedFrame()
        stats.recordDroppedFrame()
        XCTAssertEqual(stats.droppedFrames, 2)
    }
}
