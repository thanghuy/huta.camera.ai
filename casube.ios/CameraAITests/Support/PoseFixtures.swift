import CoreGraphics
@testable import CameraAI

/// Synthetic people for matcher tests and benchmarks (preview space, y down).
enum PoseFixtures {
    /// Joint positions of a person standing face-on, as (x offset from the body's
    /// centre line, y from the head top), both in fractions of the body height.
    private static let layout: [PoseJoint: (x: CGFloat, y: CGFloat)] = [
        .nose: (0, 0.08),
        .leftEye: (-0.02, 0.065), .rightEye: (0.02, 0.065),
        .leftEar: (-0.04, 0.075), .rightEar: (0.04, 0.075),
        .neck: (0, 0.17),
        .leftShoulder: (-0.11, 0.19), .rightShoulder: (0.11, 0.19),
        .leftElbow: (-0.13, 0.33), .rightElbow: (0.13, 0.33),
        .leftWrist: (-0.13, 0.45), .rightWrist: (0.13, 0.45),
        .leftHip: (-0.07, 0.52), .rightHip: (0.07, 0.52),
        .leftKnee: (-0.06, 0.72), .rightKnee: (0.06, 0.72),
        .leftAnkle: (-0.06, 0.94), .rightAnkle: (0.06, 0.94),
    ]

    /// A standing person whose head top is at `top`, centred on `centerX`.
    /// `only` keeps a subset of joints; `confidence` applies to every joint.
    static func person(
        centerX: CGFloat = 0.5,
        top: CGFloat = 0.1,
        height: CGFloat = 0.8,
        confidence: Double = 0.9,
        only: Set<PoseJoint>? = nil
    ) -> PoseSnapshot {
        var pose = PoseSnapshot()
        for (joint, offset) in layout where only?.contains(joint) ?? true {
            pose.points[joint] = CGPoint(x: centerX + offset.x * height, y: top + offset.y * height)
            pose.confidences[joint] = confidence
        }
        return pose
    }

    /// Every joint except these.
    static func person(without missing: Set<PoseJoint>, centerX: CGFloat = 0.5, height: CGFloat = 0.8) -> PoseSnapshot {
        person(centerX: centerX, height: height, only: Set(PoseJoint.allCases).subtracting(missing))
    }

    /// A guide frame of the box's size × `scale`, centred on the box's centre + offset
    /// (offset in fractions of the frame's own size).
    static func frame(around box: CGRect, scale: CGFloat = 1, dx: CGFloat = 0, dy: CGFloat = 0) -> GuideFrame {
        let width = box.width * scale
        let height = box.height * scale
        return GuideFrame(rect: CGRect(
            x: box.midX - width / 2 + dx * width,
            y: box.midY - height / 2 + dy * height,
            width: width,
            height: height
        ))
    }
}
