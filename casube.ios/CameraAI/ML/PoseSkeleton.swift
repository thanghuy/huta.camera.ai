import CoreGraphics

// PURE data — no UIKit / Vision imports. Shared by the skeleton overlay.

/// Stick-figure topology over `PoseJoint`s.
enum PoseSkeleton {
    /// Bones to draw between joints (draw a bone only if both ends are present).
    static let bones: [(PoseJoint, PoseJoint)] = [
        // Head
        (.nose, .neck),
        // Shoulders
        (.neck, .leftShoulder), (.neck, .rightShoulder),
        // Arms
        (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
        // Torso
        (.leftShoulder, .leftHip), (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),
        // Legs
        (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee), (.rightKnee, .rightAnkle),
    ]
}
