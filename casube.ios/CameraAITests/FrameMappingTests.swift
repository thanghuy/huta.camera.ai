import XCTest
import ImageIO
@testable import CameraAI

/// Pure tests for buffer → viewfinder coordinate mapping (aspect-fill center
/// crop + front-camera mirroring). No camera needed.
final class FrameMappingTests: XCTestCase {

    private let portrait3x4: CGFloat = 3.0 / 4.0

    private func assertPoint(_ p: CGPoint?, _ x: CGFloat, _ y: CGFloat, file: StaticString = #filePath, line: UInt = #line) {
        guard let p else { return XCTFail("point was dropped", file: file, line: line) }
        XCTAssertEqual(p.x, x, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(p.y, y, accuracy: 0.0001, file: file, line: line)
    }

    // MARK: Buffer aspect

    func testOrientedAspectSwapsForRotatedOrientations() {
        XCTAssertEqual(FrameMapping.orientedAspect(width: 1920, height: 1440, orientation: .right), 0.75, accuracy: 0.0001)
        XCTAssertEqual(FrameMapping.orientedAspect(width: 1920, height: 1440, orientation: .leftMirrored), 0.75, accuracy: 0.0001)
        XCTAssertEqual(FrameMapping.orientedAspect(width: 1440, height: 1920, orientation: .up), 0.75, accuracy: 0.0001)
        XCTAssertEqual(FrameMapping.orientedAspect(width: 1920, height: 1440, orientation: .up), 4.0 / 3.0, accuracy: 0.0001)
    }

    // MARK: Identity

    func testIdentityWhenAspectsMatch() {
        let rect = FrameMapping.visibleRect(bufferAspect: portrait3x4, boxAspect: AspectRatio.r4_3.previewRatio)
        XCTAssertEqual(rect, CGRect(x: 0, y: 0, width: 1, height: 1))

        assertPoint(FrameMapping.map(CGPoint(x: 0.3, y: 0.6), bufferAspect: portrait3x4, boxAspect: portrait3x4, mirrored: false), 0.3, 0.6)
        assertPoint(FrameMapping.map(CGPoint(x: 0, y: 1), bufferAspect: portrait3x4, boxAspect: portrait3x4, mirrored: false), 0, 1)
    }

    func testIdentityPoseIsUnchanged() {
        let pose = PoseSnapshot.standing()
        let mapped = FrameMapping.map(pose, bufferAspect: portrait3x4, boxAspect: portrait3x4, mirrored: false)
        XCTAssertEqual(mapped.points.count, pose.points.count)
        for (joint, p) in pose.points {
            assertPoint(mapped.points[joint], p.x, p.y)
        }
    }

    // MARK: Center crop

    func testSixteenNineBoxOnThreeFourBufferCropsSides() {
        let box = AspectRatio.r16_9.previewRatio // 9/16
        let rect = FrameMapping.visibleRect(bufferAspect: portrait3x4, boxAspect: box)
        // Visible width = (9/16) / (3/4) = 0.75 of the buffer, centered.
        XCTAssertEqual(rect.minX, 0.125, accuracy: 0.0001)
        XCTAssertEqual(rect.width, 0.75, accuracy: 0.0001)
        XCTAssertEqual(rect.minY, 0, accuracy: 0.0001)
        XCTAssertEqual(rect.height, 1, accuracy: 0.0001)

        assertPoint(FrameMapping.map(CGPoint(x: 0.5, y: 0.5), bufferAspect: portrait3x4, boxAspect: box, mirrored: false), 0.5, 0.5)
        assertPoint(FrameMapping.map(CGPoint(x: 0.125, y: 0.2), bufferAspect: portrait3x4, boxAspect: box, mirrored: false), 0, 0.2)
        assertPoint(FrameMapping.map(CGPoint(x: 0.875, y: 0.9), bufferAspect: portrait3x4, boxAspect: box, mirrored: false), 1, 0.9)
        assertPoint(FrameMapping.map(CGPoint(x: 0.3, y: 0.4), bufferAspect: portrait3x4, boxAspect: box, mirrored: false), (0.3 - 0.125) / 0.75, 0.4)
    }

    func testSquareBoxOnThreeFourBufferCropsTopAndBottom() {
        let box = AspectRatio.r1_1.previewRatio
        let rect = FrameMapping.visibleRect(bufferAspect: portrait3x4, boxAspect: box)
        // Visible height = (3/4) / 1 = 0.75 of the buffer, centered.
        XCTAssertEqual(rect.minY, 0.125, accuracy: 0.0001)
        XCTAssertEqual(rect.height, 0.75, accuracy: 0.0001)
        XCTAssertEqual(rect.width, 1, accuracy: 0.0001)

        assertPoint(FrameMapping.map(CGPoint(x: 0.4, y: 0.2), bufferAspect: portrait3x4, boxAspect: box, mirrored: false), 0.4, 0.1)
    }

    func testCropMatchesPhotoSaverCropRect() {
        // The viewfinder crop and the saved-photo crop must frame the same area.
        let photo = CGSize(width: 3024, height: 4032)
        for ratio in AspectRatio.allCases {
            let crop = ratio.cropRect(for: photo)
            let visible = FrameMapping.visibleRect(bufferAspect: photo.width / photo.height, boxAspect: ratio.previewRatio)
            XCTAssertEqual(crop.minX / photo.width, visible.minX, accuracy: 0.001, "\(ratio.rawValue)")
            XCTAssertEqual(crop.minY / photo.height, visible.minY, accuracy: 0.001, "\(ratio.rawValue)")
            XCTAssertEqual(crop.width / photo.width, visible.width, accuracy: 0.001, "\(ratio.rawValue)")
            XCTAssertEqual(crop.height / photo.height, visible.height, accuracy: 0.001, "\(ratio.rawValue)")
        }
    }

    // MARK: Mirroring

    func testMirroringFlipsX() {
        assertPoint(FrameMapping.map(CGPoint(x: 0.3, y: 0.6), bufferAspect: portrait3x4, boxAspect: portrait3x4, mirrored: true), 0.7, 0.6)

        let box = AspectRatio.r16_9.previewRatio
        let unmirrored = FrameMapping.map(CGPoint(x: 0.3, y: 0.4), bufferAspect: portrait3x4, boxAspect: box, mirrored: false)
        let mirrored = FrameMapping.map(CGPoint(x: 0.3, y: 0.4), bufferAspect: portrait3x4, boxAspect: box, mirrored: true)
        XCTAssertNotNil(unmirrored)
        XCTAssertNotNil(mirrored)
        if let unmirrored, let mirrored {
            XCTAssertEqual(mirrored.x, 1 - unmirrored.x, accuracy: 0.0001)
            XCTAssertEqual(mirrored.y, unmirrored.y, accuracy: 0.0001)
        }
    }

    // MARK: Out of box

    func testPointsOutsideVisibleBoxAreDropped() {
        let box = AspectRatio.r16_9.previewRatio
        XCTAssertNil(FrameMapping.map(CGPoint(x: 0.05, y: 0.5), bufferAspect: portrait3x4, boxAspect: box, mirrored: false))
        XCTAssertNil(FrameMapping.map(CGPoint(x: 0.95, y: 0.5), bufferAspect: portrait3x4, boxAspect: box, mirrored: true))
        XCTAssertNil(FrameMapping.map(CGPoint(x: 0.5, y: 0.05), bufferAspect: portrait3x4, boxAspect: AspectRatio.r1_1.previewRatio, mirrored: false))
    }

    func testPoseMappingDropsOutOfBoxJointsAndTheirConfidences() {
        var pose = PoseSnapshot()
        pose.points[.nose] = CGPoint(x: 0.5, y: 0.2)
        pose.points[.leftWrist] = CGPoint(x: 0.05, y: 0.5) // cropped away in 16:9
        pose.confidences[.nose] = 0.9
        pose.confidences[.leftWrist] = 0.8

        let mapped = FrameMapping.map(pose, bufferAspect: portrait3x4, boxAspect: AspectRatio.r16_9.previewRatio, mirrored: false)
        XCTAssertEqual(Set(mapped.points.keys), [.nose])
        XCTAssertEqual(Set(mapped.confidences.keys), [.nose])
        XCTAssertEqual(mapped.confidences[.nose] ?? 0, 0.9, accuracy: 0.0001)
    }
}
