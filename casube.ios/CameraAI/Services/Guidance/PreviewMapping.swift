import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Converts pose points from camera-buffer space to preview-box space.
///
/// Vision reports points normalized to the UPRIGHT camera buffer (portrait 3:4 for the
/// `.photo` preset). The preview box shows that buffer aspect-FILLED into the selected
/// ratio, so part of the buffer is cropped away:
/// - 4:3 box (3:4 portrait) = same shape → identity;
/// - 16:9 box (9:16 portrait) is narrower → the sides are cropped (75% of the width visible);
/// - 1:1 box is wider → top and bottom are cropped (75% of the height visible).
/// Guide frames are defined in preview space, so the matcher works on mapped points.
/// Points outside 0…1 after mapping are off-screen.
struct PreviewMapping: Equatable {
    /// Width / height of the upright camera buffer for the `.photo` preset (3:4 portrait).
    static let photoSourceAspect: CGFloat = 3.0 / 4.0

    /// Fraction of the buffer's width and height visible in the preview.
    let visibleWidth: CGFloat
    let visibleHeight: CGFloat
    /// Flip x (only if the front-camera buffer is not already mirrored like the preview;
    /// Vision's `.leftMirrored` orientation already mirrors it — confirm on a device).
    let mirrored: Bool

    init(ratio: AspectRatio, sourceAspect: CGFloat = PreviewMapping.photoSourceAspect, mirrored: Bool = false) {
        let previewAspect = ratio.previewRatio
        if previewAspect < sourceAspect {
            visibleWidth = previewAspect / sourceAspect
            visibleHeight = 1
        } else {
            visibleWidth = 1
            visibleHeight = sourceAspect / previewAspect
        }
        self.mirrored = mirrored
    }

    func map(_ point: CGPoint) -> CGPoint {
        let x = (point.x - (1 - visibleWidth) / 2) / visibleWidth
        let y = (point.y - (1 - visibleHeight) / 2) / visibleHeight
        return CGPoint(x: mirrored ? 1 - x : x, y: y)
    }

    func map(_ pose: PoseSnapshot) -> PoseSnapshot {
        var out = pose
        for (joint, point) in pose.points {
            out.points[joint] = map(point)
        }
        return out
    }

    func map(_ poses: [PoseSnapshot]) -> [PoseSnapshot] {
        poses.map { self.map($0) }
    }
}
