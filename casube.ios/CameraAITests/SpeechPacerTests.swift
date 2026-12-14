import XCTest
@testable import CameraAI

final class SpeechPacerTests: XCTestCase {
    func testSpeaksFirstLineImmediately() {
        var pacer = SpeechPacer()
        XCTAssertEqual(pacer.next("a", now: 0), "a")
        XCTAssertEqual(pacer.lastLine, "a")
    }

    func testDoesNotRepeatTheCurrentLine() {
        var pacer = SpeechPacer()
        _ = pacer.next("a", now: 0)
        XCTAssertNil(pacer.next("a", now: 0.1))
        XCTAssertNil(pacer.next("a", now: 5))
    }

    func testWaitsForTheGapThenSpeaksTheLatestLine() {
        var pacer = SpeechPacer()
        _ = pacer.next("a", now: 0)
        XCTAssertNil(pacer.next("b", now: 1))
        XCTAssertNil(pacer.next("c", now: 1.9))
        XCTAssertEqual(pacer.next("c", now: 2), "c")
    }

    func testFlickerBackToTheSpokenLineStaysQuiet() {
        var pacer = SpeechPacer()
        _ = pacer.next("a", now: 0)
        XCTAssertNil(pacer.next("b", now: 0.5))
        XCTAssertNil(pacer.next("a", now: 3))
    }

    func testNilForgetsTheLineSoItIsSpokenAgain() {
        var pacer = SpeechPacer()
        _ = pacer.next("a", now: 0)
        XCTAssertNil(pacer.next(nil, now: 1))
        XCTAssertNil(pacer.lastLine)
        XCTAssertNil(pacer.next("a", now: 1.5), "still inside the gap")
        XCTAssertEqual(pacer.next("a", now: 2), "a")
    }

    func testOtherSpeechRestartsTheGap() {
        var pacer = SpeechPacer()
        _ = pacer.next("a", now: 0)
        pacer.didSpeak(now: 3)
        XCTAssertNil(pacer.next("b", now: 4))
        XCTAssertEqual(pacer.next("b", now: 5), "b")
    }

    func testResetSpeaksImmediately() {
        var pacer = SpeechPacer()
        _ = pacer.next("a", now: 0)
        pacer.reset()
        XCTAssertEqual(pacer.next("a", now: 0.5), "a")
    }
}
