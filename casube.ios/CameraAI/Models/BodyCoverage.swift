// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Which body parts must be visible for a person to count, and where their box ends.
enum BodyCoverage: Equatable {
    /// Head to feet.
    case fullBody
    /// Head to waist.
    case halfBody
    /// Face and shoulders.
    case headAndShoulders

    /// Every group must have at least one confidently detected joint.
    var requiredJointGroups: [Set<PoseJoint>] {
        let head: Set<PoseJoint> = [.nose, .neck]
        let leftShoulder: Set<PoseJoint> = [.leftShoulder]
        let rightShoulder: Set<PoseJoint> = [.rightShoulder]
        let hips: Set<PoseJoint> = [.leftHip, .rightHip]
        let ankles: Set<PoseJoint> = [.leftAnkle, .rightAnkle]
        let nose: Set<PoseJoint> = [.nose]
        let eyes: Set<PoseJoint> = [.leftEye, .rightEye]
        switch self {
        case .fullBody: return [head, leftShoulder, rightShoulder, hips, ankles]
        case .halfBody: return [head, leftShoulder, rightShoulder, hips]
        case .headAndShoulders: return [nose, eyes, leftShoulder, rightShoulder]
        }
    }

    /// Joints that shape the person's box for this coverage (others are ignored,
    /// e.g. knees don't stretch a half-body box).
    var boxJoints: Set<PoseJoint> {
        switch self {
        case .fullBody: Set(PoseJoint.allCases)
        case .halfBody: Set(PoseJoint.allCases).subtracting([.leftKnee, .rightKnee, .leftAnkle, .rightAnkle])
        case .headAndShoulders: [.nose, .neck, .leftEye, .rightEye, .leftEar, .rightEar, .leftShoulder, .rightShoulder]
        }
    }
}
