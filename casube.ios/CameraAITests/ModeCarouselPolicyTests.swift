import XCTest
@testable import CameraAI

/// The carousel picks a mode only once scrolling stops (`docs/plan-mode-carousel.md`).
final class ModeCarouselPolicyTests: XCTestCase {
    private typealias Outcome = ModeCarouselPolicy.Outcome<ShotMode>

    private func outcome(_ selected: ShotMode, _ centered: ShotMode?, scrolling: Bool = false, locked: Bool = false) -> Outcome {
        ModeCarouselPolicy.outcome(selected: selected, centered: centered, isScrolling: scrolling, isLocked: locked)
    }

    func testNothingHappensWhileScrolling() {
        XCTAssertEqual(outcome(.fullBody, .group, scrolling: true), .none)
        XCTAssertEqual(outcome(.fullBody, nil, scrolling: true), .none)
        XCTAssertEqual(outcome(.fullBody, .group, scrolling: true, locked: true), .none)
    }

    func testStoppingOnAnotherModeSelectsIt() {
        XCTAssertEqual(outcome(.fullBody, .group), .select(.group))
        XCTAssertEqual(outcome(.group, .free), .select(.free))
    }

    func testStoppingOnTheSelectedModeDoesNothing() {
        // Breaks the select → scroll to it → select again loop.
        for mode in ShotMode.allCases {
            XCTAssertEqual(outcome(mode, mode), .none, "\(mode)")
            XCTAssertEqual(outcome(mode, mode, locked: true), .none, "\(mode)")
        }
    }

    func testLockedScrollsBackInsteadOfSelecting() {
        XCTAssertEqual(outcome(.fullBody, .group, locked: true), .revert(to: .fullBody))
    }

    func testUnknownCenterScrollsBack() {
        XCTAssertEqual(outcome(.closeUp, nil), .revert(to: .closeUp))
    }

    func testOnlyCapturingAndReviewingLockTheMode() {
        let countdown = CaptureFlow.Countdown(kind: .auto, endsAt: 3, total: 3)
        XCTAssertFalse(ModeCarouselPolicy.isLocked(.aiming))
        XCTAssertFalse(ModeCarouselPolicy.isLocked(.countdown(countdown)), "changing the mode cancels a countdown")
        XCTAssertTrue(ModeCarouselPolicy.isLocked(.capturing))
        XCTAssertTrue(ModeCarouselPolicy.isLocked(.reviewing))
    }

    func testEdgeInsetCentersTheEndItems() {
        XCTAssertEqual(ModeCarouselPolicy.edgeInset(viewport: 393, item: 64), 164.5)
        XCTAssertEqual(ModeCarouselPolicy.edgeInset(viewport: 280, item: 44), 118)
        // Never negative, even when an item is wider than the viewport.
        XCTAssertEqual(ModeCarouselPolicy.edgeInset(viewport: 40, item: 64), 0)
    }

    func testWorksForAnyNumberOfItems() {
        // A long list (future modes): every item can be selected and is stable once selected.
        let items = Array(0..<30)
        for item in items {
            XCTAssertEqual(ModeCarouselPolicy.outcome(selected: 0, centered: item, isScrolling: false, isLocked: false),
                           item == 0 ? .none : .select(item))
            XCTAssertEqual(ModeCarouselPolicy.outcome(selected: item, centered: item, isScrolling: false, isLocked: false), .none)
        }
    }
}
