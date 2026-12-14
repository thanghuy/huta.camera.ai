import XCTest
@testable import CameraAI

final class ZoomTests: XCTestCase {
    func testBackCameraWithUltraWideOffersAllThree() {
        XCTAssertEqual(Zoom.options(isFrontCamera: false, hasUltraWide: true), [.x0_5, .x1, .x2])
    }

    func testFrontCameraHidesHalf() {
        XCTAssertEqual(Zoom.options(isFrontCamera: true, hasUltraWide: true), [.x1, .x2])
    }

    func testNoUltraWideHidesHalf() {
        XCTAssertEqual(Zoom.options(isFrontCamera: false, hasUltraWide: false), [.x1, .x2])
    }

    func testUnavailableZoomFallsBackToOne() {
        let front = Zoom.options(isFrontCamera: true, hasUltraWide: true)
        XCTAssertEqual(Zoom.x0_5.available(in: front), .x1)
        XCTAssertEqual(Zoom.x2.available(in: front), .x2)
    }

    func testDisplayFactors() {
        XCTAssertEqual(Zoom.allCases.map(\.displayFactor), [0.5, 1, 2])
    }
}
