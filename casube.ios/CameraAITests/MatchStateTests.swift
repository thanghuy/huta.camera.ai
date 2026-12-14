import XCTest
@testable import CameraAI

final class MatchStateTests: XCTestCase {
    func testLowLightReplacesEverythingButPerfect() {
        XCTAssertEqual(MatchState.none.shown(isLowLight: true), .lowlight)
        XCTAssertEqual(MatchState.far.shown(isLowLight: true), .lowlight)
        XCTAssertEqual(MatchState.close.shown(isLowLight: true), .lowlight)
        XCTAssertEqual(MatchState.perfect.shown(isLowLight: true), .perfect)
    }

    func testEnoughLightShowsTheMatch() {
        for state in MatchState.allCases {
            XCTAssertEqual(state.shown(isLowLight: false), state)
        }
    }
}
