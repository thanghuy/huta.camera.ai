import XCTest
@testable import CameraAI

final class LightMeterTests: XCTestCase {
    func testDarkAfterOneSecondBelowThreshold() {
        var meter = LightMeter()
        XCTAssertFalse(meter.feed(brightness: -2, now: 0))
        XCTAssertFalse(meter.feed(brightness: -2, now: 0.9))
        XCTAssertTrue(meter.feed(brightness: -2, now: 1.0))
    }

    func testABriefDipIsIgnored() {
        var meter = LightMeter()
        meter.feed(brightness: -2, now: 0)
        meter.feed(brightness: 0, now: 0.5)
        meter.feed(brightness: -2, now: 0.6)
        XCTAssertFalse(meter.feed(brightness: -2, now: 1.2))
        XCTAssertTrue(meter.feed(brightness: -2, now: 1.6))
    }

    func testClearsOnlyAboveTheUpperThreshold() {
        var meter = LightMeter()
        meter.feed(brightness: -3, now: 0)
        meter.feed(brightness: -3, now: 1)
        XCTAssertTrue(meter.isDark)
        // Between the thresholds: stays dark however long.
        meter.feed(brightness: -1, now: 2)
        XCTAssertTrue(meter.feed(brightness: -1, now: 5))
        meter.feed(brightness: 1, now: 6)
        XCTAssertTrue(meter.feed(brightness: 1, now: 6.5))
        XCTAssertFalse(meter.feed(brightness: 1, now: 7))
    }

    func testMissingBrightnessKeepsTheVerdict() {
        var meter = LightMeter()
        meter.feed(brightness: -2, now: 0)
        meter.feed(brightness: -2, now: 1)
        XCTAssertTrue(meter.feed(brightness: nil, now: 5))
    }

    func testReset() {
        var meter = LightMeter()
        meter.feed(brightness: -2, now: 0)
        meter.feed(brightness: -2, now: 1)
        meter.reset()
        XCTAssertFalse(meter.isDark)
    }
}
