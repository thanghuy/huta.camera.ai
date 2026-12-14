import XCTest
@testable import CameraAI

final class DeviceOrientationTests: XCTestCase {
    func testResolvesPortraitAndLandscape() {
        XCTAssertEqual(DeviceOrientation.resolve(rawValue: 1, current: .landscapeLeft), .portrait)
        XCTAssertEqual(DeviceOrientation.resolve(rawValue: 3, current: .portrait), .landscapeLeft)
        XCTAssertEqual(DeviceOrientation.resolve(rawValue: 4, current: .portrait), .landscapeRight)
    }

    func testFlatUpsideDownAndUnknownKeepTheCurrentOrientation() {
        for raw in [0, 2, 5, 6] {
            XCTAssertEqual(DeviceOrientation.resolve(rawValue: raw, current: .landscapeRight), .landscapeRight, "raw \(raw)")
            XCTAssertEqual(DeviceOrientation.resolve(rawValue: raw, current: .portrait), .portrait, "raw \(raw)")
        }
    }

    func testLayoutRotationTurnsTheTopTowardsTheUser() {
        XCTAssertEqual(DeviceOrientation.portrait.layoutRotationDegrees, 0)
        XCTAssertEqual(DeviceOrientation.landscapeLeft.layoutRotationDegrees, 90)
        XCTAssertEqual(DeviceOrientation.landscapeRight.layoutRotationDegrees, -90)
        XCTAssertFalse(DeviceOrientation.portrait.isLandscape)
        XCTAssertTrue(DeviceOrientation.landscapeLeft.isLandscape)
        XCTAssertTrue(DeviceOrientation.landscapeRight.isLandscape)
    }

    func testCaptureAngles() {
        XCTAssertEqual(DeviceOrientation.portrait.captureRotationAngle, 90)
        XCTAssertEqual(DeviceOrientation.landscapeLeft.captureRotationAngle, 0)
        XCTAssertEqual(DeviceOrientation.landscapeRight.captureRotationAngle, 180)
    }
}
