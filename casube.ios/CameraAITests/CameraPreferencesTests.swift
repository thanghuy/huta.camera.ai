import XCTest
@testable import CameraAI

final class CameraPreferencesTests: XCTestCase {
    func testDefaultsFollowDecisionD9() {
        let prefs = CameraPreferences.defaults
        XCTAssertTrue(prefs.autoCapture)
        XCTAssertEqual(prefs.timer, .off)
        XCTAssertFalse(prefs.flash)
        XCTAssertTrue(prefs.grid)
        XCTAssertFalse(prefs.voice)
    }

    func testRoundTrip() {
        var prefs = CameraPreferences()
        prefs.autoCapture = false
        prefs.timer = .tenSeconds
        prefs.flash = true
        prefs.grid = false
        prefs.voice = true
        XCTAssertEqual(CameraPreferences.decode(prefs.encoded()), prefs)
    }

    func testMissingOrBrokenDataGivesDefaults() {
        XCTAssertEqual(CameraPreferences.decode(nil), .defaults)
        XCTAssertEqual(CameraPreferences.decode(Data("not json".utf8)), .defaults)
    }

    func testMissingKeysKeepTheirDefaults() {
        let prefs = CameraPreferences.decode(Data(#"{"voice":true}"#.utf8))
        XCTAssertTrue(prefs.voice)
        XCTAssertTrue(prefs.grid)
        XCTAssertTrue(prefs.autoCapture)
        XCTAssertEqual(prefs.timer, .off)
    }

    func testUnknownTimerValueFallsBackToOff() {
        let prefs = CameraPreferences.decode(Data(#"{"timer":7,"flash":true}"#.utf8))
        XCTAssertEqual(prefs.timer, .off)
        XCTAssertTrue(prefs.flash)
    }
}
