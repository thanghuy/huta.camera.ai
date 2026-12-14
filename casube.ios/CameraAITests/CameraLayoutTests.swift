import CoreGraphics
import XCTest
@testable import CameraAI

final class CameraLayoutTests: XCTestCase {
    private let phone = CGSize(width: 402, height: 778)

    func testEveryRatioReachesBothEdges() {
        for ratio in AspectRatio.allCases {
            let frame = CameraLayout.previewFrame(in: phone, topBar: 48, ratio: ratio)
            XCTAssertEqual(frame.minX, 0, accuracy: 0.001)
            XCTAssertEqual(frame.width, phone.width, accuracy: 0.001)
            XCTAssertEqual(frame.width / frame.height, ratio.previewRatio, accuracy: 0.001)
        }
    }

    func testTallRatioSitsUnderTheTopBarAndTheControls() {
        let frame = CameraLayout.previewFrame(in: phone, topBar: 48, ratio: .r16_9)
        XCTAssertEqual(frame.minY, 48, accuracy: 0.001)
        XCTAssertEqual(CameraLayout.bottomOverlap(preview: frame, container: phone, controlsHeight: 180), frame.maxY - 598, accuracy: 0.001)
    }

    func testSquareIsCentredInTheFourByThreeSlot() {
        let tall = CameraLayout.previewFrame(in: phone, topBar: 48, ratio: .r4_3)
        let square = CameraLayout.previewFrame(in: phone, topBar: 48, ratio: .r1_1)
        XCTAssertEqual(square.midY, tall.midY, accuracy: 0.001)
    }

    func testAShortScreenNeverOverflows() {
        let small = CGSize(width: 375, height: 647)
        let frame = CameraLayout.previewFrame(in: small, topBar: 48, ratio: .r16_9)
        XCTAssertEqual(frame.minY, 0, accuracy: 0.001)
        XCTAssertEqual(frame.height, 647, accuracy: 0.001)
        XCTAssertLessThanOrEqual(frame.width, small.width)
    }
}
