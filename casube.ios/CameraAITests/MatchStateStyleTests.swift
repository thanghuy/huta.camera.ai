import XCTest
@testable import CameraAI

/// The per-state look table (`MatchState+Style`). iOS only: it reads the app's UI types.
final class MatchStateStyleTests: XCTestCase {
    func testOnlyNoneIsDashedAndOnlyPerfectIsMatched() {
        for state in MatchState.allCases {
            XCTAssertEqual(state.isFrameDashed, state == .none, "\(state)")
            XCTAssertEqual(state.hasFrameGlow, state == .perfect, "\(state)")
            XCTAssertEqual(state.frameLineWidth, state == .perfect ? Sizes.Stroke.matched : Sizes.Stroke.regular, "\(state)")
        }
    }

    func testPercentShowsOnlyForTheScoredStates() {
        XCTAssertEqual(MatchState.allCases.filter(\.showsPercent), [.far, .close, .perfect])
    }

    func testEveryStateHasAnIconAndCloseFollowsTheDirection() {
        for state in MatchState.allCases {
            XCTAssertFalse(state.icon(direction: nil).isEmpty, "\(state)")
        }
        XCTAssertEqual(MatchState.close.icon(direction: .left), Icon.arrowLeft)
        XCTAssertEqual(MatchState.close.icon(direction: nil), Icon.moveCloser)
        XCTAssertEqual(MatchState.far.icon(direction: .left), Icon.matchFar, "only close shows the direction")
    }

    func testStatesWithAFixedIconDoNotDependOnTheDirection() {
        for state in MatchState.allCases where state != .close {
            XCTAssertNotNil(state.style.icon, "\(state)")
        }
        XCTAssertNil(MatchState.close.style.icon)
    }
}
