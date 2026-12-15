import XCTest
@testable import CameraAI

/// Guide frames computed from `ShotSpec` (`docs/plan-shot-spec.md`).
final class GuideFrameBuilderTests: XCTestCase {
    /// The design table (`docs/plan-new-flow-v2.md` appendix A.2, 16:9 rows as shipped before the
    /// spec: the tall frames end higher so they clear the bottom controls). `[left, top, width, height]` in %.
    private let oldTable: [(ShotMode, AspectRatio, [CGFloat])] = [
        (.fullBody, .r4_3, [22, 14, 56, 72]), (.fullBody, .r16_9, [25, 8, 50, 57]), (.fullBody, .r1_1, [33, 12, 34, 78]),
        (.halfBody, .r4_3, [19, 16, 62, 58]), (.halfBody, .r16_9, [15, 15, 70, 50]), (.halfBody, .r1_1, [22, 14, 56, 70]),
        (.closeUp, .r4_3, [21, 20, 58, 44]), (.closeUp, .r16_9, [17, 20, 66, 40]), (.closeUp, .r1_1, [24, 16, 52, 56]),
        (.couple, .r4_3, [12, 16, 76, 64]), (.couple, .r16_9, [8, 13, 84, 52]), (.couple, .r1_1, [12, 14, 76, 72]),
        (.group, .r4_3, [6, 25, 88, 50]), (.group, .r16_9, [4, 21, 92, 44]), (.group, .r1_1, [6, 22, 88, 56]),
    ]

    /// Cells that are meant to differ from the old table: the full-body frame now keeps one
    /// shape on screen at every ratio (it was 0.58 / 0.49 / 0.44 wide-over-tall).
    private let intendedChanges: Set<String> = ["fullBody 4:3", "fullBody 1:1"]

    private func key(_ mode: ShotMode, _ ratio: AspectRatio) -> String { "\(mode) \(ratio.rawValue)" }

    // MARK: Against the old table

    func testFramesStayCloseToTheOldTableExceptWhereChanged() {
        for (mode, ratio, old) in oldTable where !intendedChanges.contains(key(mode, ratio)) {
            let rect = mode.guideFrame(for: ratio).rect
            XCTAssertEqual(rect.minX, old[0] / 100, accuracy: 0.025, key(mode, ratio) + " left")
            XCTAssertEqual(rect.minY, old[1] / 100, accuracy: 0.001, key(mode, ratio) + " top")
            XCTAssertEqual(rect.width, old[2] / 100, accuracy: 0.05, key(mode, ratio) + " width")
            XCTAssertEqual(rect.height, old[3] / 100, accuracy: 0.001, key(mode, ratio) + " height")
        }
    }

    func testTopAndHeightNeverChangeFromTheOldTable() {
        // Headroom and height are authored values; only the width is computed.
        for (mode, ratio, old) in oldTable {
            let rect = mode.guideFrame(for: ratio).rect
            XCTAssertEqual(rect.minY, old[1] / 100, accuracy: 0.001, key(mode, ratio))
            XCTAssertEqual(rect.height, old[3] / 100, accuracy: 0.001, key(mode, ratio))
        }
    }

    // MARK: Invariants

    func testEveryFrameFitsAndClearsTheControls() {
        let box = CGRect(x: 0, y: 0, width: 1, height: 1)
        for spec in ShotSpec.all where spec.base != nil {
            for ratio in AspectRatio.allCases {
                let rect = GuideFrameBuilder.frame(for: spec, ratio: ratio).rect
                XCTAssertTrue(box.contains(rect), key(spec.mode, ratio))
                XCTAssertLessThanOrEqual(rect.maxY, 1 - GuideFrameBuilder.bottomSafeInset(for: ratio) + 0.0001, key(spec.mode, ratio) + " bottom")
                XCTAssertGreaterThan(rect.width, 0.2, key(spec.mode, ratio))
            }
        }
    }

    func testFramesSitOnTheirAnchorLine() {
        // Middle, or a rule-of-thirds line (the grid's vertical lines), upright and sideways.
        for spec in ShotSpec.all where spec.base != nil {
            for ratio in AspectRatio.allCases {
                for isLandscape in [false, true] where spec.manualFrames[FrameKey(ratio: ratio, isLandscape: isLandscape)] == nil {
                    let rect = GuideFrameBuilder.frame(for: spec, ratio: ratio, isLandscape: isLandscape).rect
                    XCTAssertEqual(rect.midX, spec.anchor.fraction, accuracy: 0.0001, key(spec.mode, ratio) + (isLandscape ? " sideways" : ""))
                }
            }
        }
    }

    func testThirdsModesMirrorEachOther() {
        for ratio in AspectRatio.allCases {
            let left = ShotMode.thirdLeft.guideFrame(for: ratio).rect
            let right = ShotMode.thirdRight.guideFrame(for: ratio).rect
            XCTAssertEqual(left.minX, 1 - right.maxX, accuracy: 0.0001, ratio.rawValue)
            XCTAssertEqual(left.size, right.size, ratio.rawValue)
            XCTAssertEqual(left.minY, right.minY, ratio.rawValue)
        }
    }

    func testAnchoredFramesStayInsideTheBox() {
        // A frame too wide for its third line is pushed back inside rather than cut off.
        XCTAssertEqual(GuideFrameBuilder.left(width: 0.9, anchor: .leftThird), 0)
        XCTAssertEqual(GuideFrameBuilder.left(width: 0.9, anchor: .rightThird), 0.1, accuracy: 0.0001)
        XCTAssertEqual(GuideFrameBuilder.left(width: 0.4, anchor: .leftThird), 1.0 / 3.0 - 0.2, accuracy: 0.0001)
        XCTAssertEqual(GuideFrameBuilder.left(width: 0.4, anchor: .center), 0.3, accuracy: 0.0001)
        XCTAssertEqual(GuideFrameBuilder.left(width: 1.2, anchor: .center), 0)
    }

    func testSceneIsSmallerThanFullBody() {
        for ratio in AspectRatio.allCases {
            XCTAssertLessThan(ShotMode.scene.guideFrame(for: ratio).rect.height, ShotMode.fullBody.guideFrame(for: ratio).rect.height, ratio.rawValue)
        }
    }

    func testSeatedIsWiderForItsHeightThanStanding() {
        XCTAssertGreaterThan(ShotSpec.spec(for: .seated).subjectAspect ?? 0, ShotSpec.spec(for: .fullBody).subjectAspect ?? 1)
    }

    func testOnePersonFramesKeepTheirShapeOnScreenAtEveryRatio() {
        for spec in ShotSpec.all {
            guard let aspect = spec.subjectAspect else { continue }
            for ratio in AspectRatio.allCases {
                let rect = GuideFrameBuilder.frame(for: spec, ratio: ratio).rect
                let onScreen = rect.width * ratio.previewRatio / rect.height
                XCTAssertEqual(onScreen, aspect, accuracy: 0.0001, key(spec.mode, ratio))
            }
        }
    }

    func testFullBodyIsTallerThanWideAtEveryRatio() {
        for ratio in AspectRatio.allCases {
            let rect = ShotMode.fullBody.guideFrame(for: ratio).rect
            XCTAssertLessThan(rect.width * ratio.previewRatio, rect.height, ratio.rawValue)
        }
    }

    func testCloseUpEyesSitNearTheUpperThird() {
        // Eyes ≈ 28% of the way down a face-and-shoulders frame whose top is just above the head.
        for ratio in AspectRatio.allCases {
            let rect = ShotMode.closeUp.guideFrame(for: ratio).rect
            let eyes = rect.minY + rect.height * 0.28
            XCTAssertEqual(eyes, 1.0 / 3.0, accuracy: 0.08, ratio.rawValue)
        }
    }

    func testCoupleAndGroupSpanTheBoxMinusTheSideMargin() {
        let spec = ShotSpec.spec(for: .couple)
        for ratio in AspectRatio.allCases {
            let margin = spec.layout(for: ratio)?.sideMargin ?? -1
            let rect = GuideFrameBuilder.frame(for: spec, ratio: ratio).rect
            XCTAssertEqual(rect.minX, margin, accuracy: 0.0001)
            XCTAssertEqual(1 - rect.maxX, margin, accuracy: 0.0001)
        }
        XCTAssertEqual(GuideFrameBuilder.frame(for: ShotSpec.spec(for: .group), ratio: .r16_9).rect.minX, 0.04, accuracy: 0.0001)
    }

    // MARK: Layout merge and manual frames

    func testOverridesChangeOnlyTheFieldsTheyName() {
        let group = ShotSpec.spec(for: .group)
        XCTAssertEqual(group.layout(for: .r4_3), LayoutParams(top: 0.25, height: 0.50, sideMargin: 0.06))
        // 1:1 names top and height, so the side margin is the base one.
        XCTAssertEqual(group.layout(for: .r1_1), LayoutParams(top: 0.22, height: 0.56, sideMargin: 0.06))
        XCTAssertEqual(group.layout(for: .r16_9), LayoutParams(top: 0.21, height: 0.44, sideMargin: 0.04))
    }

    func testFreeModeHasNoFrameButTheWholeBox() {
        let spec = ShotSpec.spec(for: .free)
        XCTAssertNil(spec.layout(for: .r4_3))
        for ratio in AspectRatio.allCases {
            XCTAssertEqual(GuideFrameBuilder.frame(for: spec, ratio: ratio).rect, CGRect(x: 0, y: 0, width: 1, height: 1))
            XCTAssertEqual(GuideFrameBuilder.frame(for: spec, ratio: ratio, isLandscape: true).rect, CGRect(x: 0, y: 0, width: 1, height: 1))
        }
    }

    func testGroupSixteenNineSidewaysIsTheHandFixedFrame() {
        XCTAssertEqual(
            GuideFrameBuilder.frame(for: ShotSpec.spec(for: .group), ratio: .r16_9, isLandscape: true),
            GuideFrame(percentLeft: 12, top: 16, width: 76, height: 64)
        )
    }

    // MARK: The table itself


    func testCropPointAndCoverageAgree() {
        XCTAssertEqual(ShotMode.fullBody.coverage, .fullBody)
        XCTAssertEqual(ShotMode.halfBody.coverage, .halfBody)
        XCTAssertEqual(ShotMode.closeUp.coverage, .headAndShoulders)
        XCTAssertEqual(ShotMode.couple.coverage, .halfBody)
        XCTAssertEqual(ShotMode.group.coverage, .halfBody)
        // Half body is cut at the waist, not at the thigh.
        XCTAssertEqual(ShotSpec.spec(for: .halfBody).cropPoint, .waist)
    }

    func testSpecsDescribeWhoMustBeInFrame() {
        XCTAssertEqual(ShotSpec.all.map(\.requiredPeople), [0, 1, 1, 1, 1, 1, 1, 1, 2, 3])
        XCTAssertEqual(ShotSpec.all.filter(\.scoresEveryone).map(\.mode), [.group])
    }
}
