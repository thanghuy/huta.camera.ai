import Vision
import CoreVideo
import CoreGraphics

/// Vision glue: runs VNDetectHumanBodyPoseRequest on camera frames (throttled)
/// and converts the result into the pure PoseSnapshot the matcher consumes.
/// Not thread-safe: used only from the camera's video queue (via FramePipeline).
final class PoseDetector {
    /// Detection cadence — full frame rate is wasted on a UI that animates at 300ms.
    private let minInterval: TimeInterval = 0.12
    private var lastRun = Date.distantPast
    private let request = VNDetectHumanBodyPoseRequest()

    private static let jointMap: [VNHumanBodyPoseObservation.JointName: PoseJoint] = [
        .nose: .nose, .neck: .neck,
        .leftShoulder: .leftShoulder, .rightShoulder: .rightShoulder,
        .leftElbow: .leftElbow, .rightElbow: .rightElbow,
        .leftWrist: .leftWrist, .rightWrist: .rightWrist,
        .leftHip: .leftHip, .rightHip: .rightHip,
        .leftKnee: .leftKnee, .rightKnee: .rightKnee,
        .leftAnkle: .leftAnkle, .rightAnkle: .rightAnkle,
    ]

    /// Returns nil when the frame is skipped by throttling; an empty snapshot
    /// means "ran but nobody detected".
    func detect(in pixelBuffer: CVPixelBuffer, orientation: CGImagePropertyOrientation) -> PoseSnapshot? {
        let now = Date()
        guard now.timeIntervalSince(lastRun) >= minInterval else { return nil }
        lastRun = now

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: orientation)
        guard (try? handler.perform([request])) != nil,
              let observations = request.results, !observations.isEmpty else {
            return PoseSnapshot()
        }

        // Several people may be detected; follow the most confidently detected
        // body (sum of joint confidences ≈ biggest / most complete person).
        var best = PoseSnapshot()
        var bestScore = 0.0
        for observation in observations {
            let snapshot = Self.snapshot(from: observation)
            let score = snapshot.confidences.values.reduce(0, +)
            if score > bestScore {
                best = snapshot
                bestScore = score
            }
        }
        return best
    }

    /// Joints in coordinates normalized to the ORIENTED buffer (0…1, origin
    /// top-left, y down). FramePipeline maps them into viewfinder coords.
    private static func snapshot(from observation: VNHumanBodyPoseObservation) -> PoseSnapshot {
        guard let recognized = try? observation.recognizedPoints(.all) else { return PoseSnapshot() }
        var snapshot = PoseSnapshot()
        for (visionJoint, joint) in jointMap {
            guard let point = recognized[visionJoint], point.confidence > 0 else { continue }
            // Vision is normalized with origin bottom-left; flip to top-left y-down.
            snapshot.points[joint] = CGPoint(x: point.location.x, y: 1 - point.location.y)
            snapshot.confidences[joint] = Double(point.confidence)
        }
        return snapshot
    }
}
