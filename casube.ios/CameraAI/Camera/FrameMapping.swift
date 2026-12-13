import CoreGraphics
import ImageIO

// PURE coordinate mapping (no UIKit / AVFoundation / Vision) — unit-tested in
// CameraAITests/FrameMappingTests.swift.
//
// Vision returns joints normalized to the full *oriented* video buffer. The
// viewfinder shows that buffer with `.resizeAspectFill` inside a box whose
// aspect is `AspectRatio.previewRatio`, i.e. a CENTER CROP of the buffer. The
// user only ever sees that crop, so everything downstream (skeleton overlay,
// matching against reference poses authored in 0…1 "frame" coords) works in
// VIEWFINDER coordinates: 0…1 of the visible box, origin top-left, y down.
//
// The saved photo uses the same center crop (`PhotoSaver.crop` →
// `AspectRatio.cropRect`), and the `.photo` preset's video buffer has the same
// 4:3 aspect as the photo, so what the user frames in the viewfinder is what
// ends up in the saved picture.
enum FrameMapping {
    /// Portrait width/height aspect of a buffer of `width`×`height` pixels after
    /// applying `orientation` (90° orientations swap the axes).
    static func orientedAspect(width: Int, height: Int, orientation: CGImagePropertyOrientation) -> CGFloat {
        guard width > 0, height > 0 else { return 1 }
        let w = CGFloat(width), h = CGFloat(height)
        return orientation.swapsAxes ? h / w : w / h
    }

    /// The part of the buffer (in buffer-normalized coords, 0…1) that is visible
    /// in an aspect-fill box of `boxAspect` (width/height).
    static func visibleRect(bufferAspect: CGFloat, boxAspect: CGFloat) -> CGRect {
        guard bufferAspect > 0, boxAspect > 0 else { return CGRect(x: 0, y: 0, width: 1, height: 1) }
        if bufferAspect > boxAspect {
            // Buffer is wider than the box → left/right are cropped.
            let w = boxAspect / bufferAspect
            return CGRect(x: (1 - w) / 2, y: 0, width: w, height: 1)
        } else {
            // Buffer is taller (or equal) → top/bottom are cropped.
            let h = bufferAspect / boxAspect
            return CGRect(x: 0, y: (1 - h) / 2, width: 1, height: h)
        }
    }

    /// Maps one buffer-normalized point (y down) to viewfinder-normalized coords.
    /// Returns nil when the point falls outside the visible box.
    /// `mirrored` flips x so the result lines up with a mirrored (front camera)
    /// preview; pass false when the buffer itself is already mirrored.
    static func map(
        _ point: CGPoint,
        bufferAspect: CGFloat,
        boxAspect: CGFloat,
        mirrored: Bool
    ) -> CGPoint? {
        let rect = visibleRect(bufferAspect: bufferAspect, boxAspect: boxAspect)
        var x = (point.x - rect.minX) / rect.width
        let y = (point.y - rect.minY) / rect.height
        let tolerance: CGFloat = 1e-9
        guard x >= -tolerance, x <= 1 + tolerance, y >= -tolerance, y <= 1 + tolerance else { return nil }
        if mirrored { x = 1 - x }
        return CGPoint(x: min(max(x, 0), 1), y: min(max(y, 0), 1))
    }

    /// Maps a whole pose; joints outside the visible box are dropped (with their
    /// confidences), exactly as if they were not detected.
    static func map(
        _ pose: PoseSnapshot,
        bufferAspect: CGFloat,
        boxAspect: CGFloat,
        mirrored: Bool
    ) -> PoseSnapshot {
        var out = PoseSnapshot()
        for (joint, point) in pose.points {
            guard let mapped = map(point, bufferAspect: bufferAspect, boxAspect: boxAspect, mirrored: mirrored) else {
                continue
            }
            out.points[joint] = mapped
            if let confidence = pose.confidences[joint] {
                out.confidences[joint] = confidence
            }
        }
        return out
    }
}

extension CGImagePropertyOrientation {
    /// True for the 90°/270° orientations, whose upright image swaps width/height.
    var swapsAxes: Bool {
        switch self {
        case .left, .leftMirrored, .right, .rightMirrored: true
        default: false
        }
    }
}
