import XCTest
@testable import CameraAI

final class ZoomBaselineTests: XCTestCase {
    func testUltraWideFirstUsesSwitchOverFactor() {
        XCTAssertEqual(ZoomBaseline.wide(firstLensIsUltraWide: true, firstSwitchOver: 2), 2, accuracy: 0.0001)
    }

    func testWideAndTeleDeviceHasBaselineOne() {
        // iPhone XS: wide + tele, the first switch-over (2.0) is wide -> tele, not ultra-wide -> wide.
        XCTAssertEqual(ZoomBaseline.wide(firstLensIsUltraWide: false, firstSwitchOver: 2), 1, accuracy: 0.0001)
    }

    func testSingleLensHasBaselineOne() {
        XCTAssertEqual(ZoomBaseline.wide(firstLensIsUltraWide: false, firstSwitchOver: nil), 1, accuracy: 0.0001)
        XCTAssertEqual(ZoomBaseline.wide(firstLensIsUltraWide: true, firstSwitchOver: nil), 1, accuracy: 0.0001)
    }

    func testGarbageSwitchOverFallsBackToOne() {
        XCTAssertEqual(ZoomBaseline.wide(firstLensIsUltraWide: true, firstSwitchOver: 0), 1, accuracy: 0.0001)
        XCTAssertEqual(ZoomBaseline.wide(firstLensIsUltraWide: true, firstSwitchOver: -3), 1, accuracy: 0.0001)
    }

    func testVideoZoomFactorScalesByBaseline() {
        XCTAssertEqual(ZoomBaseline.videoZoomFactor(displayFactor: 0.5, baseline: 2, minimum: 1, maximum: 15), 1, accuracy: 0.0001)
        XCTAssertEqual(ZoomBaseline.videoZoomFactor(displayFactor: 1, baseline: 2, minimum: 1, maximum: 15), 2, accuracy: 0.0001)
        XCTAssertEqual(ZoomBaseline.videoZoomFactor(displayFactor: 2, baseline: 1, minimum: 1, maximum: 15), 2, accuracy: 0.0001)
    }

    func testVideoZoomFactorIsClamped() {
        XCTAssertEqual(ZoomBaseline.videoZoomFactor(displayFactor: 0.5, baseline: 1, minimum: 1, maximum: 10), 1, accuracy: 0.0001)
        XCTAssertEqual(ZoomBaseline.videoZoomFactor(displayFactor: 2, baseline: 8, minimum: 1, maximum: 10), 10, accuracy: 0.0001)
    }
}
