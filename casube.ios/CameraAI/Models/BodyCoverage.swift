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
    /// Half body doesn't need the hips: a seated person's hips are often hidden behind
    /// a table or their arms, so the matcher estimates them from the shoulders instead.
    var requiredJointGroups: [Set<PoseJoint>] {
        switch self {
        case .fullBody: Self.fullBodyGroups
        case .halfBody: Self.halfBodyGroups
        case .headAndShoulders: Self.headAndShouldersGroups
        }
    }

    /// Joints that shape the person's box for this coverage (others are ignored:
    /// knees don't stretch a half-body box, and neither do hands — a hand on the chin or
    /// holding a phone would make the box jump with every gesture).
    var boxJoints: Set<PoseJoint> {
        switch self {
        case .fullBody: Self.fullBodyBox
        case .halfBody: Self.halfBodyBox
        case .headAndShoulders: Self.headAndShouldersBox
        }
    }

    // Built once: these are read for every person on every frame.
    private static let head: Set<PoseJoint> = [.nose, .neck]
    private static let leftShoulder: Set<PoseJoint> = [.leftShoulder]
    private static let rightShoulder: Set<PoseJoint> = [.rightShoulder]
    private static let hips: Set<PoseJoint> = [.leftHip, .rightHip]
    private static let ankles: Set<PoseJoint> = [.leftAnkle, .rightAnkle]
    private static let nose: Set<PoseJoint> = [.nose]
    private static let eyes: Set<PoseJoint> = [.leftEye, .rightEye]

    private static let fullBodyGroups = [head, leftShoulder, rightShoulder, hips, ankles]
    private static let halfBodyGroups = [head, leftShoulder, rightShoulder]
    private static let headAndShouldersGroups = [nose, eyes, leftShoulder, rightShoulder]

    private static let fullBodyBox = Set(PoseJoint.allCases)
    private static let headAndShouldersBox: Set<PoseJoint> = [
        .nose, .neck, .leftEye, .rightEye, .leftEar, .rightEar, .leftShoulder, .rightShoulder,
    ]
    private static let halfBodyBox = headAndShouldersBox.union(hips)
}
