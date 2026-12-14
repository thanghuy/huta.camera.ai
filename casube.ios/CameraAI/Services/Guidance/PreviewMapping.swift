import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Converts pose points from camera-buffer space to preview-box space.
///
/// Vision reports points normalized to the UPRIGHT camera buffer (portrait 3:4 for the
/// `.photo` preset; 4:3 when the phone is held sideways). The preview box shows that buffer
/// aspect-FILLED into the selected ratio, so part of the buffer is cropped away. Upright:
/// - 4:3 box (3:4 portrait) = same shape → identity;
/// - 16:9 box (9:16 portrait) is narrower → the sides are cropped (75% of the width visible);
/// - 1:1 box is wider → top and bottom are cropped (75% of the height visible).
/// Sideways the same happens turned: 16:9 crops top and bottom, 1:1 crops the sides.
/// Guide frames are defined in preview space, so the matcher works on mapped points.
/// Points outside 0…1 after mapping are off-screen.
struct PreviewMapping: Equatable {
    /// Width / height of the upright camera buffer for the `.photo` preset (3:4 portrait).
    static let photoSourceAspect: CGFloat = 3.0 / 4.0
    /// The same buffer upright with the phone held sideways (4:3).
    static let landscapeSourceAspect: CGFloat = 4.0 / 3.0

    /// Fraction of the buffer's width and height visible in the preview.
    let visibleWidth: CGFloat
    let visibleHeight: CGFloat
    /// Flip x (only if the front-camera buffer is not already mirrored like the preview;
    /// Vision's `.leftMirrored` orientation already mirrors it — confirm on a device).
    let mirrored: Bool

    init(ratio: AspectRatio, isLandscape: Bool, mirrored: Bool = false) {
        self.init(
            previewAspect: ratio.boxRatio(isLandscape: isLandscape),
            sourceAspect: isLandscape ? Self.landscapeSourceAspect : Self.photoSourceAspect,
            mirrored: mirrored
        )
    }

    init(ratio: AspectRatio, sourceAspect: CGFloat = PreviewMapping.photoSourceAspect, mirrored: Bool = false) {
        self.init(previewAspect: ratio.previewRatio, sourceAspect: sourceAspect, mirrored: mirrored)
    }

    /// `previewAspect` / `sourceAspect`: width / height of the box and of the upright buffer.
    init(previewAspect: CGFloat, sourceAspect: CGFloat, mirrored: Bool = false) {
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
        out.points = pose.points.mapValues { self.map($0) }
        return out
    }

    func map(_ poses: [PoseSnapshot]) -> [PoseSnapshot] {
        poses.map { self.map($0) }
    }
}
