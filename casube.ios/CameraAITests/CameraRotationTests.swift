import XCTest
@testable import CameraAI

final class CameraRotationTests: XCTestCase {
    private func angles(isFront: Bool, portraitAngle: CGFloat) -> [CGFloat] {
        [DeviceOrientation.portrait, .landscapeLeft, .landscapeRight].map {
            CameraRotation.angle(orientation: $0, isFront: isFront, portraitAngle: portraitAngle)
        }
    }

    func testClassicSensors() {
        XCTAssertEqual(angles(isFront: false, portraitAngle: 90), [90, 0, 180])
        XCTAssertEqual(angles(isFront: true, portraitAngle: 90), [90, 180, 0])
    }

    func testASensorMountedAnotherWayShiftsEveryAngle() {
        XCTAssertEqual(angles(isFront: true, portraitAngle: 0), [0, 90, 270])
    }

    func testVisionOrientations() {
        // .right, .up, .down behind; .leftMirrored, .downMirrored, .upMirrored in front.
        XCTAssertEqual([90, 0, 180].map { CameraRotation.exifOrientation(angle: $0, isFront: false) }, [6, 1, 3])
        XCTAssertEqual([90, 180, 0].map { CameraRotation.exifOrientation(angle: $0, isFront: true) }, [5, 4, 2])
    }
}
