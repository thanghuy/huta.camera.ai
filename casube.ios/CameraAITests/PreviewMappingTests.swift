import XCTest
@testable import CameraAI

final class PreviewMappingTests: XCTestCase {
    private func assertPoint(_ a: CGPoint, _ b: CGPoint, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.x, b.x, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(a.y, b.y, accuracy: 0.0001, file: file, line: line)
    }

    func testFourThreeIsIdentity() {
        let mapping = PreviewMapping(ratio: .r4_3)
        XCTAssertEqual(mapping.visibleWidth, 1, accuracy: 0.0001)
        XCTAssertEqual(mapping.visibleHeight, 1, accuracy: 0.0001)
        assertPoint(mapping.map(CGPoint(x: 0.3, y: 0.7)), CGPoint(x: 0.3, y: 0.7))
    }

    func testSixteenNineCropsTheSides() {
        let mapping = PreviewMapping(ratio: .r16_9)
        XCTAssertEqual(mapping.visibleWidth, 0.75, accuracy: 0.0001)
        assertPoint(mapping.map(CGPoint(x: 0.125, y: 0.4)), CGPoint(x: 0, y: 0.4))
        assertPoint(mapping.map(CGPoint(x: 0.875, y: 0.4)), CGPoint(x: 1, y: 0.4))
        assertPoint(mapping.map(CGPoint(x: 0.5, y: 0.5)), CGPoint(x: 0.5, y: 0.5))
        // Outside the visible part → off-screen.
        XCTAssertLessThan(mapping.map(CGPoint(x: 0.05, y: 0.5)).x, 0)
    }

    func testSquareCropsTopAndBottom() {
        let mapping = PreviewMapping(ratio: .r1_1)
        XCTAssertEqual(mapping.visibleHeight, 0.75, accuracy: 0.0001)
        assertPoint(mapping.map(CGPoint(x: 0.2, y: 0.125)), CGPoint(x: 0.2, y: 0))
        assertPoint(mapping.map(CGPoint(x: 0.2, y: 0.875)), CGPoint(x: 0.2, y: 1))
    }

    func testMirroredFlipsX() {
        let mapping = PreviewMapping(ratio: .r4_3, mirrored: true)
        assertPoint(mapping.map(CGPoint(x: 0.2, y: 0.3)), CGPoint(x: 0.8, y: 0.3))
    }

    func testMapsEveryJointAndKeepsConfidence() {
        let pose = PoseFixtures.person(confidence: 0.7)
        let mapped = PreviewMapping(ratio: .r16_9).map([pose, pose])
        XCTAssertEqual(mapped.count, 2)
        XCTAssertEqual(Set(mapped[0].points.keys), Set(pose.points.keys))
        XCTAssertEqual(mapped[0].confidences, pose.confidences)
        assertPoint(mapped[0].points[.nose]!, PreviewMapping(ratio: .r16_9).map(pose.points[.nose]!))
    }

    // MARK: Landscape (GĐ 7)

    func testLandscapeFourThreeIsIdentity() {
        let mapping = PreviewMapping(ratio: .r4_3, isLandscape: true)
        XCTAssertEqual(mapping.visibleWidth, 1, accuracy: 0.0001)
        XCTAssertEqual(mapping.visibleHeight, 1, accuracy: 0.0001)
    }

    func testLandscapeSixteenNineCropsTopAndBottom() {
        let mapping = PreviewMapping(ratio: .r16_9, isLandscape: true)
        XCTAssertEqual(mapping.visibleWidth, 1, accuracy: 0.0001)
        XCTAssertEqual(mapping.visibleHeight, 0.75, accuracy: 0.0001)
        assertPoint(mapping.map(CGPoint(x: 0.3, y: 0.125)), CGPoint(x: 0.3, y: 0))
    }

    func testLandscapeSquareCropsTheSides() {
        let mapping = PreviewMapping(ratio: .r1_1, isLandscape: true)
        XCTAssertEqual(mapping.visibleWidth, 0.75, accuracy: 0.0001)
        XCTAssertEqual(mapping.visibleHeight, 1, accuracy: 0.0001)
    }

    func testPortraitFlagMatchesTheDefault() {
        for ratio in AspectRatio.allCases {
            XCTAssertEqual(PreviewMapping(ratio: ratio, isLandscape: false), PreviewMapping(ratio: ratio))
        }
    }
}
