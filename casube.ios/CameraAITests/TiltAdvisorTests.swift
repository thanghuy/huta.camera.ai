import XCTest
@testable import CameraAI

final class TiltAdvisorTests: XCTestCase {
    private func advise(roll: Double = 0, pitch: Double = 0, _ coverage: BodyCoverage? = .fullBody) -> TiltAdvice {
        TiltAdvisor.advise(rollDegrees: roll, pitchDegrees: pitch, coverage: coverage)
    }

    func testLevelPhoneIsFine() {
        XCTAssertEqual(advise(), .fine)
        XCTAssertEqual(advise(roll: 2.9, pitch: 5), .fine)
        XCTAssertEqual(advise(roll: -2.9, pitch: 5), .fine)
    }

    func testSmallRollIsAdvisedButDoesNotStopAuto() {
        XCTAssertEqual(advise(roll: 4), TiltAdvice(issue: .turnedClockwise, blocksAuto: false))
        XCTAssertEqual(advise(roll: -4), TiltAdvice(issue: .turnedCounterClockwise, blocksAuto: false))
    }

    func testBigRollStopsAuto() {
        XCTAssertEqual(advise(roll: 8), TiltAdvice(issue: .turnedClockwise, blocksAuto: true))
        XCTAssertEqual(advise(roll: -8), TiltAdvice(issue: .turnedCounterClockwise, blocksAuto: true))
    }

    func testRollBeatsPitch() {
        XCTAssertEqual(advise(roll: 5, pitch: 40).issue, .turnedClockwise)
    }

    func testFullBodyLikesALittleUpwardAngle() {
        XCTAssertEqual(advise(pitch: 10, .fullBody), .fine)
        XCTAssertEqual(advise(pitch: 15, .fullBody), TiltAdvice(issue: .aimedTooHigh, blocksAuto: false))
        XCTAssertEqual(advise(pitch: 25, .fullBody), TiltAdvice(issue: .aimedTooHigh, blocksAuto: true))
        XCTAssertEqual(advise(pitch: -10, .fullBody), TiltAdvice(issue: .aimedTooLow, blocksAuto: false))
    }

    func testCloseUpDislikesLookingUp() {
        XCTAssertEqual(advise(pitch: 10, .headAndShoulders).issue, .aimedTooHigh)
        XCTAssertEqual(advise(pitch: -10, .headAndShoulders), .fine)
    }

    func testEveryCoverageHasARangeContainingLevel() {
        for coverage in [BodyCoverage.fullBody, .halfBody, .headAndShoulders] {
            XCTAssertTrue(TiltAdvisor.pitchRange(for: coverage).contains(0))
        }
    }

    func testFreeModeChecksOnlyTheHorizon() {
        XCTAssertEqual(advise(pitch: 40, nil), .fine)
        XCTAssertEqual(advise(roll: 7, nil), TiltAdvice(issue: .turnedClockwise, blocksAuto: true))
    }

    func testPhoneLyingFlatGivesNoPitchAdvice() {
        XCTAssertEqual(advise(pitch: -80), .fine)
        XCTAssertEqual(advise(pitch: 85), .fine)
    }
}
