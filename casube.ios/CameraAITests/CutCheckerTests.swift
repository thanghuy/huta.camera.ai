import XCTest
@testable import CameraAI

final class CutCheckerTests: XCTestCase {
    private func issue(_ pose: PoseSnapshot, _ coverage: BodyCoverage) throws -> CutIssue? {
        let visible = FrameMatcher.visibleJoints(of: pose)
        let subject = try XCTUnwrap(FrameMatcher.subjectBox(of: pose, coverage: coverage))
        return CutChecker.issue(visible: visible, subject: subject, coverage: coverage)
    }

    // MARK: Checker

    func testPersonWellInsideTheFrameHasNoCut() throws {
        XCTAssertNil(try issue(PoseFixtures.person(), .fullBody))
        XCTAssertNil(try issue(PoseFixtures.person(), .halfBody))
        XCTAssertNil(try issue(PoseFixtures.person(), .headAndShoulders))
    }

    func testHeadAtTheTopEdgeIsClipped() throws {
        XCTAssertEqual(try issue(PoseFixtures.person(top: -0.02), .fullBody), .headClipped)
    }

    func testFeetAtTheBottomEdgeAreClipped() throws {
        XCTAssertEqual(try issue(PoseFixtures.person(top: 0.22), .fullBody), .feetClipped)
    }

    func testKneesAreOnlyAProblemWhenTheShotIsNotFullBody() throws {
        let kneesAtEdge = PoseFixtures.person(top: 0.4)
        XCTAssertEqual(try issue(kneesAtEdge, .halfBody), .jointAtBottomEdge)
        // The same person in a full-body shot is cut at the knees only if the feet are gone too —
        // here the ankles are off screen, so the shot has no box at all.
        XCTAssertNil(FrameMatcher.subjectBox(of: kneesAtEdge, coverage: .fullBody))
    }

    func testElbowAtTheBottomEdgeIsAProblemForACloseUp() throws {
        var pose = PoseFixtures.person()
        pose.points[.leftElbow] = CGPoint(x: 0.4, y: 0.98)
        XCTAssertEqual(try issue(pose, .headAndShoulders), .jointAtBottomEdge)
    }

    func testHeadClippedWinsOverAJointCut() throws {
        var pose = PoseFixtures.person(top: -0.02)
        pose.points[.leftKnee] = CGPoint(x: 0.4, y: 0.98)
        XCTAssertEqual(try issue(pose, .halfBody), .headClipped)
    }

    func testEveryCutHasADirectionThatMovesTheSubjectAwayFromTheEdge() {
        XCTAssertEqual(CutIssue.headClipped.direction, .down)
        XCTAssertEqual(CutIssue.feetClipped.direction, .up)
        XCTAssertEqual(CutIssue.jointAtBottomEdge.direction, .down)
    }

    // MARK: Effect on the match

    private func perfect() -> MatchResult {
        MatchResult(state: .perfect, percent: 97, direction: nil, personCount: 1)
    }

    func testNoCutLeavesTheResultAlone() {
        XCTAssertEqual(FrameMatcher.applying(cut: nil, to: perfect()), perfect())
    }

    func testCutHoldsAPerfectFitBackWithTheFixingArrow() {
        let result = FrameMatcher.applying(cut: .headClipped, to: perfect())
        XCTAssertEqual(result.state, .close)
        XCTAssertEqual(result.percent, FrameMatcher.Tuning.perfectFrom - 1)
        XCTAssertEqual(result.direction, .down)
        XCTAssertEqual(result.cut, .headClipped)
    }

    func testCutDoesNotOverrideSizingOrPositionAdvice() {
        let off = MatchResult(state: .close, percent: 70, direction: .left, personCount: 1)
        let result = FrameMatcher.applying(cut: .feetClipped, to: off)
        XCTAssertEqual(result.state, .close)
        XCTAssertEqual(result.percent, 70)
        XCTAssertEqual(result.direction, .left)
        XCTAssertEqual(result.cut, .feetClipped)
    }

    func testPerfectlyFramedPersonWithTheHeadAtTheEdgeIsNotPerfect() throws {
        let pose = PoseFixtures.person(top: -0.02)
        let box = try XCTUnwrap(FrameMatcher.subjectBox(of: pose, coverage: .fullBody))
        let frame = PoseFixtures.frame(around: box)
        let result = FrameMatcher.match(persons: [pose], mode: .fullBody, frame: frame)
        XCTAssertEqual(result.state, .close)
        XCTAssertEqual(result.cut, .headClipped)
        XCTAssertEqual(result.direction, .down)
    }

    func testCleanCropStaysPerfect() throws {
        let pose = PoseFixtures.person()
        let box = try XCTUnwrap(FrameMatcher.subjectBox(of: pose, coverage: .fullBody))
        let result = FrameMatcher.match(persons: [pose], mode: .fullBody, frame: PoseFixtures.frame(around: box))
        XCTAssertEqual(result.state, .perfect)
        XCTAssertNil(result.cut)
    }

    func testSmootherPassesTheCutThrough() {
        var smoother = MatchSmoother()
        let result = smoother.feed(MatchResult(state: .close, percent: 80, direction: .down, personCount: 1, cut: .headClipped), now: 0)
        XCTAssertEqual(result.cut, .headClipped)
    }
}
