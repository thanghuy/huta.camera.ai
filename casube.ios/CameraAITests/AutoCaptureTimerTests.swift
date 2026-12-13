import XCTest
@testable import CameraAI

/// Pure tests for the "hold the pose" auto-capture timer.
final class AutoCaptureTimerTests: XCTestCase {

    func testFiresAfterHoldingPerfect() {
        var timer = AutoCaptureTimer()
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 10.0), .init(progress: 0, fire: false))
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 10.4).progress, 0.5, accuracy: 0.0001)
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 10.8), .init(progress: 1, fire: true))
    }

    func testLeavingPerfectResetsProgress() {
        var timer = AutoCaptureTimer()
        _ = timer.update(isPerfect: true, enabled: true, now: 0)
        _ = timer.update(isPerfect: true, enabled: true, now: 0.6)
        XCTAssertEqual(timer.update(isPerfect: false, enabled: true, now: 0.7), .init(progress: 0, fire: false))
        // Hold restarts from scratch.
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 0.8).progress, 0, accuracy: 0.0001)
        XCTAssertFalse(timer.update(isPerfect: true, enabled: true, now: 1.5).fire)
        XCTAssertTrue(timer.update(isPerfect: true, enabled: true, now: 1.6).fire)
    }

    func testDisabledNeverFires() {
        var timer = AutoCaptureTimer()
        for i in 0..<30 {
            XCTAssertEqual(timer.update(isPerfect: true, enabled: false, now: Double(i) * 0.1), .init(progress: 0, fire: false))
        }
    }

    func testCooldownAfterShot() {
        var timer = AutoCaptureTimer()
        _ = timer.update(isPerfect: true, enabled: true, now: 0)
        XCTAssertTrue(timer.update(isPerfect: true, enabled: true, now: 0.8).fire)
        // Still holding during the 2.5 s cooldown → nothing.
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 2.0), .init(progress: 0, fire: false))
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 3.2), .init(progress: 0, fire: false))
        // After the cooldown a new hold starts.
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 3.4), .init(progress: 0, fire: false))
        XCTAssertTrue(timer.update(isPerfect: true, enabled: true, now: 4.2).fire)
    }

    func testManualShotStartsCooldown() {
        var timer = AutoCaptureTimer()
        _ = timer.update(isPerfect: true, enabled: true, now: 0)
        timer.noteShot(at: 0.5)
        XCTAssertEqual(timer.update(isPerfect: true, enabled: true, now: 0.9), .init(progress: 0, fire: false))
        XCTAssertFalse(timer.update(isPerfect: true, enabled: true, now: 2.9).fire)
    }
}
