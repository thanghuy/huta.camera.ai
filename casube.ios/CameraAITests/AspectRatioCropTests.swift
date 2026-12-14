import XCTest
@testable import CameraAI

/// The aspect ratio drives the post-capture crop.
final class AspectRatioCropTests: XCTestCase {
    func testCropRectForPortraitPhoto() {
        let size = CGSize(width: 3024, height: 4032) // 3:4 sensor
        let rect43 = AspectRatio.r4_3.cropRect(for: size)
        XCTAssertEqual(rect43, CGRect(origin: .zero, size: size)) // already 3:4

        let rect11 = AspectRatio.r1_1.cropRect(for: size)
        XCTAssertEqual(rect11.width, 3024, accuracy: 0.5)
        XCTAssertEqual(rect11.height, 3024, accuracy: 0.5)
        XCTAssertEqual(rect11.midY, size.height / 2, accuracy: 0.5)

        let rect169 = AspectRatio.r16_9.cropRect(for: size)
        XCTAssertEqual(rect169.height / rect169.width, 16.0 / 9.0, accuracy: 0.001)
        XCTAssertLessThanOrEqual(rect169.width, size.width)
    }

    func testCropRectForLandscapePhoto() {
        let size = CGSize(width: 4032, height: 3024)
        let rect169 = AspectRatio.r16_9.cropRect(for: size)
        XCTAssertEqual(rect169.width / rect169.height, 16.0 / 9.0, accuracy: 0.001)
        XCTAssertEqual(rect169.midX, size.width / 2, accuracy: 0.5)
    }

    func testPreviewRatios() {
        XCTAssertEqual(AspectRatio.r4_3.previewRatio, 0.75, accuracy: 0.0001)
        XCTAssertEqual(AspectRatio.r16_9.previewRatio, 0.5625, accuracy: 0.0001)
        XCTAssertEqual(AspectRatio.r1_1.previewRatio, 1, accuracy: 0.0001)
    }

    func testBoxRatioTurnsWithThePhone() {
        XCTAssertEqual(AspectRatio.r4_3.boxRatio(isLandscape: false), 3.0 / 4.0, accuracy: 0.0001)
        XCTAssertEqual(AspectRatio.r4_3.boxRatio(isLandscape: true), 4.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(AspectRatio.r16_9.boxRatio(isLandscape: true), 16.0 / 9.0, accuracy: 0.0001)
        XCTAssertEqual(AspectRatio.r1_1.boxRatio(isLandscape: true), 1, accuracy: 0.0001)
    }
}
