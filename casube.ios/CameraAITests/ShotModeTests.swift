import XCTest
@testable import CameraAI

/// Shot modes, the guide-frame table (`docs/plan-new-flow-v2.md` appendix A.2) and small models.
final class ShotModeTests: XCTestCase {
    func testGuideFramesMatchTheDesignTable() {
        XCTAssertEqual(ShotMode.fullBody.guideFrame(for: .r4_3).rect, CGRect(x: 0.22, y: 0.14, width: 0.56, height: 0.72))
        XCTAssertEqual(ShotMode.closeUp.guideFrame(for: .r16_9).rect, CGRect(x: 0.17, y: 0.20, width: 0.66, height: 0.40))
        XCTAssertEqual(ShotMode.group.guideFrame(for: .r1_1).rect, CGRect(x: 0.06, y: 0.22, width: 0.88, height: 0.56))
    }

    func testEveryGuideFrameFitsInThePreview() {
        let preview = CGRect(x: 0, y: 0, width: 1, height: 1)
        for mode in ShotMode.allCases {
            for ratio in AspectRatio.allCases {
                let rect = mode.guideFrame(for: ratio).rect
                XCTAssertTrue(preview.contains(rect), "\(mode) \(ratio.rawValue)")
                XCTAssertGreaterThan(rect.width, 0.3, "\(mode) \(ratio.rawValue)")
            }
        }
    }

    func testRequiredPeopleAndCoverage() {
        XCTAssertEqual(ShotMode.allCases.map(\.requiredPeople), [1, 1, 1, 2, 3])
        XCTAssertEqual(ShotMode.allCases.map(\.coverage), [.fullBody, .halfBody, .headAndShoulders, .halfBody, .halfBody])
        XCTAssertEqual(ShotMode.allCases.filter(\.scoresEveryone), [.group])
    }

    func testBoxJointsMatchCoverage() {
        XCTAssertTrue(BodyCoverage.fullBody.boxJoints.contains(.leftAnkle))
        XCTAssertFalse(BodyCoverage.halfBody.boxJoints.contains(.leftKnee))
        XCTAssertFalse(BodyCoverage.headAndShoulders.boxJoints.contains(.leftWrist))
        // Every required joint also shapes the box.
        for coverage in [BodyCoverage.fullBody, .halfBody, .headAndShoulders] {
            for group in coverage.requiredJointGroups {
                XCTAssertTrue(group.isSubset(of: coverage.boxJoints), "\(coverage)")
            }
        }
    }

    func testGuideFrameScalesToTheView() {
        let frame = GuideFrame(percentLeft: 25, top: 10, width: 50, height: 80)
        XCTAssertEqual(frame.rect(in: CGSize(width: 400, height: 600)), CGRect(x: 100, y: 60, width: 200, height: 480))
    }

    func testTimerCycles() {
        XCTAssertEqual(TimerOption.off.next, .threeSeconds)
        XCTAssertEqual(TimerOption.threeSeconds.next, .tenSeconds)
        XCTAssertEqual(TimerOption.tenSeconds.next, .off)
        XCTAssertEqual(TimerOption.allCases.map(\.seconds), [0, 3, 10])
    }

    func testLateralDirections() {
        XCTAssertEqual(MoveDirection.allCases.filter(\.isLateral), [.up, .down, .left, .right])
    }
}
