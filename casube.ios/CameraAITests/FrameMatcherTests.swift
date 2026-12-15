import XCTest
@testable import CameraAI

final class FrameMatcherTests: XCTestCase {
    private let person = PoseFixtures.person()

    private func boxOf(_ pose: PoseSnapshot, _ coverage: BodyCoverage = .fullBody, file: StaticString = #filePath, line: UInt = #line) throws -> CGRect {
        try XCTUnwrap(FrameMatcher.subjectBox(of: pose, coverage: coverage), file: file, line: line)
    }

    // MARK: Subject box

    func testFullBodyBoxCoversHeadTopToFeet() throws {
        let box = try boxOf(person)
        // Head top: nose 0.164 − 0.9 × (neck − nose) = 0.164 − 0.9 × 0.072.
        XCTAssertEqual(box.minY, 0.164 - 0.9 * 0.072, accuracy: 0.0001)
        // Feet: ankles 0.852 + 4% of the head-top → ankle height.
        XCTAssertEqual(box.maxY, 0.852 + 0.04 * (0.852 - box.minY), accuracy: 0.0001)
        // Wrists ±0.104, plus 15% of the shoulder width (0.176) each side.
        XCTAssertEqual(box.minX, 0.5 - 0.104 - 0.15 * 0.176, accuracy: 0.0001)
        XCTAssertEqual(box.maxX, 0.5 + 0.104 + 0.15 * 0.176, accuracy: 0.0001)
    }

    func testHalfBodyBoxEndsAtTheHips() throws {
        let box = try boxOf(person, .halfBody)
        XCTAssertEqual(box.maxY, 0.1 + 0.52 * 0.8, accuracy: 0.0001)
    }

    func testCloseUpBoxEndsBelowTheShoulders() throws {
        let box = try boxOf(person, .headAndShoulders)
        let shoulderY: CGFloat = 0.1 + 0.19 * 0.8
        XCTAssertEqual(box.maxY, shoulderY + 0.6 * 0.072, accuracy: 0.0001)
        // Arms don't widen a close-up.
        XCTAssertEqual(box.minX, 0.5 - 0.088 - 0.15 * 0.176, accuracy: 0.0001)
    }

    func testHalfBodyIgnoresTheHands() throws {
        var raised = person
        raised.points[.leftWrist] = CGPoint(x: 0.2, y: 0.02)
        raised.points[.rightWrist] = CGPoint(x: 0.8, y: 0.3)
        XCTAssertEqual(try boxOf(raised, .halfBody), try boxOf(person, .halfBody))
    }

    func testHalfBodyEstimatesHiddenHipsFromTheShoulders() throws {
        // Seated behind a table: no hips. Shoulders at 0.252, 0.176 apart; nose → neck 0.072.
        let seated = PoseFixtures.person(without: [.leftHip, .rightHip, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle])
        let box = try boxOf(seated, .halfBody)
        XCTAssertEqual(box.maxY, 0.252 + max(1.4 * 0.176, 3.0 * 0.072), accuracy: 0.0001)
        // Close to where the real hips are (0.516).
        XCTAssertEqual(box.maxY, try boxOf(person, .halfBody).maxY, accuracy: 0.03)
    }

    func testOutlineCoversHeadTopToFeet() throws {
        let outline = try XCTUnwrap(FrameMatcher.observation(of: person, coverage: .halfBody)).outline
        // Same reach as the full-body box: every joint, head top, feet and side padding.
        let full = try boxOf(person)
        XCTAssertEqual(outline.minY, full.minY, accuracy: 0.0001)
        XCTAssertEqual(outline.maxY, full.maxY, accuracy: 0.0001)
        XCTAssertEqual(outline.minX, full.minX, accuracy: 0.0001)
        XCTAssertEqual(outline.maxX, full.maxX, accuracy: 0.0001)
    }

    func testMissingRequiredJointsGiveNoBox() {
        XCTAssertNil(FrameMatcher.subjectBox(of: PoseFixtures.person(without: [.leftAnkle, .rightAnkle]), coverage: .fullBody))
        XCTAssertNil(FrameMatcher.subjectBox(of: PoseFixtures.person(without: [.rightShoulder]), coverage: .halfBody))
        XCTAssertNil(FrameMatcher.subjectBox(of: PoseFixtures.person(without: [.leftEye, .rightEye]), coverage: .headAndShoulders))
        XCTAssertNil(FrameMatcher.subjectBox(of: PoseSnapshot(), coverage: .halfBody))
    }

    func testOneOfAGroupIsEnough() {
        // Only one ankle, only one hip, neck without nose.
        let pose = PoseFixtures.person(without: [.leftAnkle, .leftHip, .nose])
        XCTAssertNotNil(FrameMatcher.subjectBox(of: pose, coverage: .fullBody))
    }

    func testLowConfidenceJointsAreIgnored() {
        let pose = PoseFixtures.person(confidence: 0.2)
        XCTAssertNil(FrameMatcher.subjectBox(of: pose, coverage: .halfBody))
        XCTAssertTrue(FrameMatcher.visibleJoints(of: pose).isEmpty)
    }

    func testOffScreenJointsAreIgnored() {
        // Feet below the preview: half body still fits, full body doesn't.
        let tall = PoseFixtures.person(top: 0.2, height: 1.0)
        XCTAssertNil(FrameMatcher.subjectBox(of: tall, coverage: .fullBody))
        XCTAssertNotNil(FrameMatcher.subjectBox(of: tall, coverage: .halfBody))
    }

    // MARK: Score

    func testSubjectFillingTheFrameIsPerfect() throws {
        let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: try boxOf(person)))
        XCTAssertEqual(result.people.count, 1)
        var scores = result
        scores.people = []
        XCTAssertEqual(scores, MatchResult(state: .perfect, percent: 100, direction: nil, personCount: 1))
    }

    func testSmallErrorsStayPerfect() throws {
        let frame = PoseFixtures.frame(around: try boxOf(person), scale: 1.08, dx: 0.05)
        let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: frame)
        XCTAssertEqual(result.state, .perfect)
        XCTAssertEqual(result.percent, 100)
    }

    func testHalfSizeSubjectIsFarAndToldToComeCloser() throws {
        let frame = PoseFixtures.frame(around: try boxOf(person), scale: 2)
        let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: frame)
        XCTAssertEqual(result.state, .far)
        XCTAssertEqual(result.direction, .closer)
        // size ratio 0.5 → 1 − (0.5 − 0.12) / 0.6.
        XCTAssertEqual(result.percent, 37)
    }

    func testSlightlyTooBigIsCloseAndToldToStepBack() throws {
        let frame = PoseFixtures.frame(around: try boxOf(person), scale: 1 / 1.2)
        let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: frame)
        XCTAssertEqual(result.state, .close)
        XCTAssertEqual(result.direction, .back)
    }

    func testFarTooBigStepsBackEvenWhenOffCentre() throws {
        let frame = PoseFixtures.frame(around: try boxOf(person), scale: 1 / 1.5, dx: 0.4)
        let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: frame)
        XCTAssertEqual(result.state, .far)
        XCTAssertEqual(result.direction, .back)
    }

    func testOffCentreSubjectGetsALateralArrow() throws {
        let box = try boxOf(person)
        // Frame shifted right → the subject must move right (screen space).
        let right = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: box, dx: 0.2))
        XCTAssertEqual(right.state, .close)
        XCTAssertEqual(right.direction, .right)
        XCTAssertEqual(right.percent, 76)

        let left = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: box, dx: -0.2))
        XCTAssertEqual(left.direction, .left)

        let up = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: box, dy: -0.2))
        XCTAssertEqual(up.direction, .up)

        let down = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: box, dy: 0.2))
        XCTAssertEqual(down.direction, .down)
    }

    func testVeryFarOffCentreIsFar() throws {
        let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: try boxOf(person), dx: 0.5))
        XCTAssertEqual(result.state, .far)
        XCTAssertEqual(result.direction, .right)
    }

    func testPercentIsWithinRange() throws {
        let box = try boxOf(person)
        for scale in stride(from: 0.2, through: 4, by: 0.3) {
            for dx in stride(from: -1.0, through: 1.0, by: 0.25) {
                let result = FrameMatcher.match(persons: [person], mode: .fullBody, frame: PoseFixtures.frame(around: box, scale: scale, dx: dx))
                XCTAssertTrue((0...100).contains(result.percent))
                XCTAssertEqual(result.direction == nil, result.state == .perfect)
            }
        }
    }

    // MARK: Who counts

    func testFreeModeScoresNothingButStillSeesPeople() {
        let result = FrameMatcher.match(persons: [PoseFixtures.person()], mode: .free, frame: ShotMode.free.guideFrame(for: .r4_3))
        XCTAssertEqual(result.state, .none)
        XCTAssertEqual(result.personCount, 1)
        XCTAssertEqual(result.people.count, 1)
    }

    func testNobodyIsNone() {
        let result = FrameMatcher.match(persons: [], mode: .fullBody, frame: ShotMode.fullBody.guideFrame(for: .r4_3))
        XCTAssertEqual(result, .empty)
    }

    func testPartlyVisiblePersonIsCountedButNone() {
        let result = FrameMatcher.match(persons: [PoseFixtures.person(without: [.leftAnkle, .rightAnkle])], mode: .fullBody, frame: ShotMode.fullBody.guideFrame(for: .r4_3))
        XCTAssertEqual(result.state, .none)
        XCTAssertEqual(result.percent, 0)
        XCTAssertEqual(result.personCount, 1)
    }

    func testAFewStrayJointsDontCountAsAPerson() {
        let stray = PoseFixtures.person(only: [.nose, .neck, .leftShoulder])
        let result = FrameMatcher.match(persons: [stray], mode: .halfBody, frame: ShotMode.halfBody.guideFrame(for: .r4_3))
        XCTAssertEqual(result.personCount, 0)
    }

    func testSinglePersonModeScoresTheLargestPerson() throws {
        let bystander = PoseFixtures.person(centerX: 0.85, top: 0.3, height: 0.3)
        let frame = PoseFixtures.frame(around: try boxOf(person))
        let result = FrameMatcher.match(persons: [bystander, person], mode: .fullBody, frame: frame)
        XCTAssertEqual(result.state, .perfect)
        // The small bystander isn't counted or outlined.
        XCTAssertEqual(result.personCount, 1)
        XCTAssertEqual(result.people.map(\.isSubject), [true])
    }

    func testStrangersInTheBackgroundDontCount() throws {
        let strangers = [0.15, 0.3, 0.85].map { PoseFixtures.person(centerX: $0, top: 0.35, height: 0.3) }
        let result = FrameMatcher.match(persons: strangers + [person], mode: .halfBody, frame: PoseFixtures.frame(around: try boxOf(person, .halfBody)))
        XCTAssertEqual(result.state, .perfect)
        XCTAssertEqual(result.personCount, 1)
    }

    func testSomeoneAsBigAsTheSubjectIsOutlinedButNotScored() throws {
        let neighbour = PoseFixtures.person(centerX: 0.85, top: 0.15, height: 0.7)
        let result = FrameMatcher.match(persons: [neighbour, person], mode: .fullBody, frame: PoseFixtures.frame(around: try boxOf(person)))
        XCTAssertEqual(result.state, .perfect)
        XCTAssertEqual(result.personCount, 2)
        XCTAssertEqual(result.people.filter(\.isSubject).count, 1)
    }

    func testSeatedPersonWithHiddenHipsIsScored() {
        let seated = PoseFixtures.person(without: [.leftHip, .rightHip, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle])
        let result = FrameMatcher.match(persons: [seated], mode: .halfBody, frame: ShotMode.halfBody.guideFrame(for: .r4_3))
        XCTAssertNotEqual(result.state, .none)
    }

    func testCoupleNeedsTwoPeople() {
        let result = FrameMatcher.match(persons: [person], mode: .couple, frame: ShotMode.couple.guideFrame(for: .r4_3))
        XCTAssertEqual(result.state, .none)
        XCTAssertEqual(result.personCount, 1)
    }

    func testCoupleScoresTheUnionOfTheTwoLargest() throws {
        let a = PoseFixtures.person(centerX: 0.35, height: 0.6)
        let b = PoseFixtures.person(centerX: 0.65, height: 0.6)
        let bystander = PoseFixtures.person(centerX: 0.9, top: 0.5, height: 0.2)
        let union = try boxOf(a, .halfBody).union(try boxOf(b, .halfBody))
        let result = FrameMatcher.match(persons: [a, bystander, b], mode: .couple, frame: PoseFixtures.frame(around: union))
        XCTAssertEqual(result.state, .perfect)
        XCTAssertEqual(result.personCount, 2)
    }

    func testGroupScoresEveryone() throws {
        let people = [0.2, 0.5, 0.8].map { PoseFixtures.person(centerX: $0, height: 0.5) }
        let union = try people.map { try boxOf($0, .halfBody) }.reduce(CGRect.null) { $0.union($1) }
        let all = FrameMatcher.match(persons: people, mode: .group, frame: PoseFixtures.frame(around: union))
        XCTAssertEqual(all.state, .perfect)
        XCTAssertEqual(all.personCount, 3)

        let two = FrameMatcher.match(persons: Array(people.prefix(2)), mode: .group, frame: PoseFixtures.frame(around: union))
        XCTAssertEqual(two.state, .none)
    }

    func testCloseUpWorksWithoutLegs() throws {
        let face = PoseFixtures.person(top: 0.2, height: 2.0, only: [.nose, .leftEye, .rightEye, .neck, .leftShoulder, .rightShoulder])
        let frame = PoseFixtures.frame(around: try boxOf(face, .headAndShoulders))
        XCTAssertEqual(FrameMatcher.match(persons: [face], mode: .closeUp, frame: frame).state, .perfect)
    }
}
