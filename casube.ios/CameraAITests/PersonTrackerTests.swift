import XCTest
@testable import CameraAI

final class PersonTrackerTests: XCTestCase {
    /// A person whose outline and scored box are the same rect (nil subject: body parts missing).
    private func person(x: CGFloat, y: CGFloat = 0.2, width: CGFloat = 0.3, height: CGFloat = 0.5, scored: Bool = true) -> PersonTracker.Observation {
        let box = CGRect(x: x, y: y, width: width, height: height)
        return PersonTracker.Observation(outline: box, subject: scored ? box : nil)
    }

    private func id(near x: CGFloat, in frame: PersonTracker.Frame, file: StaticString = #filePath, line: UInt = #line) throws -> Int {
        try XCTUnwrap(frame.people.first { abs($0.outline.minX - x) < 0.05 }?.id, file: file, line: line)
    }

    private func subjectIDs(_ frame: PersonTracker.Frame) -> [Int] {
        frame.people.filter(\.isSubject).map(\.id)
    }

    // MARK: Identity

    func testIdsSurviveVisionReorderingPeople() throws {
        var tracker = PersonTracker()
        let first = tracker.update([person(x: 0.1), person(x: 0.6)], for: .halfBody, now: 0)
        let second = tracker.update([person(x: 0.6), person(x: 0.1)], for: .halfBody, now: 0.12)
        XCTAssertEqual(try id(near: 0.1, in: first), try id(near: 0.1, in: second))
        XCTAssertEqual(try id(near: 0.6, in: first), try id(near: 0.6, in: second))
        XCTAssertNotEqual(try id(near: 0.1, in: second), try id(near: 0.6, in: second))
    }

    func testBoxesAreSmoothed() throws {
        var tracker = PersonTracker()
        _ = tracker.update([person(x: 0.2)], for: .halfBody, now: 0)
        let moved = tracker.update([person(x: 0.24)], for: .halfBody, now: 0.12)
        let outline = try XCTUnwrap(moved.people.first).outline
        XCTAssertEqual(outline.minX, 0.22, accuracy: 0.0001)
        XCTAssertEqual(outline.width, 0.3, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(moved.subjects.first).minX, 0.22, accuracy: 0.0001)
    }

    func testSomeoneElseFarAwayIsANewPerson() {
        var tracker = PersonTracker()
        let first = tracker.update([person(x: 0.05)], for: .halfBody, now: 0)
        let second = tracker.update([person(x: 0.65)], for: .halfBody, now: 0.12)
        // Still the old one for a moment, plus the newcomer.
        XCTAssertEqual(second.people.count, 2)
        XCTAssertNotEqual(first.people.first?.id, second.people.last?.id)
    }

    func testAMissedDetectionKeepsThePersonForAMoment() {
        var tracker = PersonTracker()
        _ = tracker.update([person(x: 0.3)], for: .halfBody, now: 0)
        let missed = tracker.update([], for: .halfBody, now: 0.12)
        XCTAssertEqual(missed.people.count, 1)
        XCTAssertEqual(missed.subjects.count, 1)
        XCTAssertTrue(tracker.update([], for: .halfBody, now: 0.5).people.isEmpty)
    }

    // MARK: Who counts

    func testSmallPeopleInTheBackgroundAreIgnored() {
        var tracker = PersonTracker()
        let frame = tracker.update(
            [person(x: 0.05, height: 0.2), person(x: 0.35, height: 0.6), person(x: 0.75, height: 0.25)],
            for: .halfBody, now: 0
        )
        XCTAssertEqual(frame.people.count, 1)
        XCTAssertEqual(frame.people.first?.outline.height, 0.6)
        XCTAssertEqual(frame.people.first?.isSubject, true)
    }

    func testGroupScoresEveryProminentPersonOnly() {
        var tracker = PersonTracker()
        let frame = tracker.update(
            [person(x: 0.0), person(x: 0.33), person(x: 0.66), person(x: 0.9, width: 0.08, height: 0.15)],
            for: .group, now: 0
        )
        XCTAssertEqual(frame.people.count, 3)
        XCTAssertEqual(frame.subjects.count, 3)
        XCTAssertTrue(frame.people.allSatisfy(\.isSubject))
    }

    func testCoupleScoresTheTwoBiggest() {
        var tracker = PersonTracker()
        let frame = tracker.update(
            [person(x: 0.0, width: 0.2, height: 0.4), person(x: 0.33), person(x: 0.66)],
            for: .couple, now: 0
        )
        XCTAssertEqual(frame.people.count, 3)
        XCTAssertEqual(frame.subjects.count, 2)
        XCTAssertFalse(frame.subjects.contains { $0.minX < 0.1 })
    }

    func testFreeModeScoresNobody() {
        var tracker = PersonTracker()
        let frame = tracker.update([person(x: 0.3)], for: .free, now: 0)
        XCTAssertEqual(frame.people.count, 1)
        XCTAssertTrue(frame.subjects.isEmpty)
        XCTAssertFalse(frame.people[0].isSubject)
    }

    // MARK: Subject lock

    func testTheSubjectIsKeptUntilSomeoneIsClearlyBiggerForAWhile() throws {
        var tracker = PersonTracker()
        let start = tracker.update([person(x: 0.05)], for: .halfBody, now: 0)
        let first = try XCTUnwrap(start.people.first?.id)

        // Slightly bigger (1.2×): never takes over.
        var t = 0.12
        while t < 2 {
            let frame = tracker.update([person(x: 0.05), person(x: 0.55, width: 0.33, height: 0.55)], for: .halfBody, now: t)
            XCTAssertEqual(subjectIDs(frame), [first])
            t += 0.12
        }

        // Clearly bigger (1.6×): takes over only after holding for `switchAfter`.
        var tracker2 = PersonTracker()
        _ = tracker2.update([person(x: 0.05)], for: .halfBody, now: 0)
        let big = person(x: 0.55, width: 0.4, height: 0.6)
        let early = tracker2.update([person(x: 0.05), big], for: .halfBody, now: 0.12)
        XCTAssertEqual(subjectIDs(early), [first])
        XCTAssertEqual(subjectIDs(tracker2.update([person(x: 0.05), big], for: .halfBody, now: 0.6)), [first])
        let late = tracker2.update([person(x: 0.05), big], for: .halfBody, now: 0.75)
        XCTAssertEqual(subjectIDs(late), [try id(near: 0.55, in: late)])
    }

    func testTheSubjectKeepsItsBoxWhileBodyPartsBrieflyDropOut() {
        var tracker = PersonTracker()
        _ = tracker.update([person(x: 0.3)], for: .halfBody, now: 0)
        let blip = tracker.update([person(x: 0.3, scored: false)], for: .halfBody, now: 0.12)
        XCTAssertEqual(blip.subjects.count, 1)
        XCTAssertEqual(blip.people.first?.isSubject, true)
        let gone = tracker.update([person(x: 0.3, scored: false)], for: .halfBody, now: 0.7)
        XCTAssertTrue(gone.subjects.isEmpty)
        XCTAssertEqual(gone.people.count, 1)
    }

    func testTheSubjectMovesOnWhenTheirBodyPartsStayHidden() throws {
        var tracker = PersonTracker()
        _ = tracker.update([person(x: 0.05), person(x: 0.55, width: 0.25, height: 0.45)], for: .halfBody, now: 0)
        let frame = tracker.update([person(x: 0.05, scored: false), person(x: 0.55, width: 0.25, height: 0.45)], for: .halfBody, now: 0.7)
        XCTAssertEqual(subjectIDs(frame), [try id(near: 0.55, in: frame)])
    }

    func testReset() {
        var tracker = PersonTracker()
        let before = tracker.update([person(x: 0.3)], for: .halfBody, now: 0)
        tracker.reset()
        XCTAssertTrue(tracker.update([], for: .halfBody, now: 0.12).people.isEmpty)
        let after = tracker.update([person(x: 0.3)], for: .halfBody, now: 0.24)
        XCTAssertNotEqual(before.people.first?.id, after.people.first?.id)
    }
}
