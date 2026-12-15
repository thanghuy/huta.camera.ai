import XCTest
@testable import CameraAI

/// Shot modes, the guide-frame table (`docs/plan-new-flow-v2.md` appendix A.2) and small models.
final class ShotModeTests: XCTestCase {
    func testGuideFramesAreComputedFromTheSpec() {
        // Headroom and height are authored; the width follows the person's shape on screen.
        let fullBody = ShotMode.fullBody.guideFrame(for: .r4_3).rect
        XCTAssertEqual(fullBody.minY, 0.14, accuracy: 0.0001)
        XCTAssertEqual(fullBody.height, 0.72, accuracy: 0.0001)
        XCTAssertEqual(ShotMode.group.guideFrame(for: .r1_1).rect, CGRect(x: 0.06, y: 0.22, width: 0.88, height: 0.56))
        XCTAssertEqual(ShotMode.couple.guideFrame(for: .r4_3).rect, CGRect(x: 0.12, y: 0.16, width: 0.76, height: 0.64))
    }

    func testEveryGuideFrameFitsInThePreview() {
        let preview = CGRect(x: 0, y: 0, width: 1, height: 1)
        for mode in ShotMode.allCases where mode.isGuided {
            for ratio in AspectRatio.allCases {
                let rect = mode.guideFrame(for: ratio).rect
                XCTAssertTrue(preview.contains(rect), "\(mode) \(ratio.rawValue)")
                XCTAssertGreaterThan(rect.width, 0.2, "\(mode) \(ratio.rawValue)")
            }
        }
    }

    func testRequiredPeopleAndCoverage() {
        XCTAssertEqual(ShotMode.allCases.map(\.requiredPeople), [0, 1, 1, 1, 2, 3, 1, 1, 1, 1])
        XCTAssertEqual(
            ShotMode.allCases.map(\.coverage),
            [.halfBody, .fullBody, .halfBody, .headAndShoulders, .halfBody, .halfBody, .fullBody, .halfBody, .halfBody, .fullBody]
        )
        XCTAssertEqual(ShotMode.allCases.filter(\.scoresEveryone), [.group])
    }

    func testBoxJointsMatchCoverage() {
        XCTAssertTrue(BodyCoverage.fullBody.boxJoints.contains(.leftAnkle))
        XCTAssertFalse(BodyCoverage.halfBody.boxJoints.contains(.leftKnee))
        XCTAssertFalse(BodyCoverage.halfBody.boxJoints.contains(.leftWrist))
        XCTAssertFalse(BodyCoverage.halfBody.requiredJointGroups.contains { $0.contains(.leftHip) })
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

    // MARK: Landscape (GĐ 7)

    func testPortraitIsTheDesignTable() {
        for mode in ShotMode.allCases where mode.isGuided {
            for ratio in AspectRatio.allCases {
                XCTAssertEqual(mode.guideFrame(for: ratio, isLandscape: false), mode.guideFrame(for: ratio))
            }
        }
    }

    func testLandscapeGroupSixteenNineIsTheDesignFrame() {
        XCTAssertEqual(
            ShotMode.group.guideFrame(for: .r16_9, isLandscape: true),
            GuideFrame(percentLeft: 12, top: 16, width: 76, height: 64)
        )
    }

    func testLandscapeFramesKeepTheSquareFramesShape() {
        for mode in ShotMode.allCases where mode.isGuided {
            let square = mode.guideFrame(for: .r1_1).rect
            // A square box looks the same either way.
            XCTAssertEqual(mode.guideFrame(for: .r1_1, isLandscape: true), mode.guideFrame(for: .r1_1))
            for ratio in [AspectRatio.r4_3, .r16_9] where !(mode == .group && ratio == .r16_9) {
                let frame = mode.guideFrame(for: ratio, isLandscape: true).rect
                XCTAssertEqual(frame.minY, square.minY, accuracy: 0.0001)
                XCTAssertEqual(frame.height, square.height, accuracy: 0.0001)
                XCTAssertEqual(frame.midX, mode.spec.anchor.fraction, accuracy: 0.0001, "\(mode) \(ratio) on its anchor")
                // Same shape on screen: width × box width ÷ (height × box height) is unchanged.
                let onScreen = frame.width * ratio.longOverShort / frame.height
                XCTAssertEqual(onScreen, square.width / square.height, accuracy: 0.0001, "\(mode) \(ratio)")
            }
        }
    }

    func testLandscapeFramesFitInThePreview() {
        for mode in ShotMode.allCases where mode.isGuided {
            for ratio in AspectRatio.allCases {
                let frame = mode.guideFrame(for: ratio, isLandscape: true).rect
                XCTAssertTrue(CGRect(x: 0, y: 0, width: 1, height: 1).contains(frame), "\(mode) \(ratio)")
            }
        }
    }
}
