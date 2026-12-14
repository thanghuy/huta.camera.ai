import CoreGraphics

// PURE pose types — no UIKit / AVFoundation / Vision imports (shared by FrameMatcher
// and its unit tests; PoseDetector converts Vision output into these).

/// Body joints tracked by the matcher (subset shared by Vision's body-pose request).
enum PoseJoint: String, CaseIterable {
    case nose, neck
    case leftEye, rightEye
    case leftEar, rightEar
    case leftShoulder, rightShoulder
    case leftElbow, rightElbow
    case leftWrist, rightWrist
    case leftHip, rightHip
    case leftKnee, rightKnee
    case leftAnkle, rightAnkle
}

/// A detected or reference pose in normalized frame coordinates
/// (x, y in 0…1, origin top-left, y pointing down).
struct PoseSnapshot: Equatable {
    var points: [PoseJoint: CGPoint] = [:]
    var confidences: [PoseJoint: Double] = [:]

    func confidence(of joint: PoseJoint) -> Double {
        confidences[joint] ?? (points[joint] != nil ? 1 : 0)
    }
}
