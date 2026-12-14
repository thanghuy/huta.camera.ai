import Vision
import CoreVideo
import CoreGraphics

/// Vision glue: runs VNDetectHumanBodyPoseRequest on camera frames (throttled) and
/// converts every detected person into the pure `PoseSnapshot` the matcher consumes.
final class PoseDetector {
    /// Detection cadence — full frame rate is wasted on a UI that animates at ~300ms.
    static let defaultInterval: TimeInterval = 0.12

    private let minInterval: TimeInterval
    private var lastRun = Date.distantPast
    private let request = VNDetectHumanBodyPoseRequest()

    /// - Parameter minInterval: minimum time between two detections; 0 disables throttling
    ///   (benchmarks, still images).
    init(minInterval: TimeInterval = PoseDetector.defaultInterval) {
        self.minInterval = minInterval
    }

    private static let jointMap: [VNHumanBodyPoseObservation.JointName: PoseJoint] = [
        .nose: .nose, .neck: .neck,
        .leftEye: .leftEye, .rightEye: .rightEye,
        .leftEar: .leftEar, .rightEar: .rightEar,
        .leftShoulder: .leftShoulder, .rightShoulder: .rightShoulder,
        .leftElbow: .leftElbow, .rightElbow: .rightElbow,
        .leftWrist: .leftWrist, .rightWrist: .rightWrist,
        .leftHip: .leftHip, .rightHip: .rightHip,
        .leftKnee: .leftKnee, .rightKnee: .rightKnee,
        .leftAnkle: .leftAnkle, .rightAnkle: .rightAnkle,
    ]

    /// Every person in a camera frame. Returns nil when the frame is skipped by
    /// throttling; an empty array means "ran but nobody detected".
    func detectAll(in pixelBuffer: CVPixelBuffer, orientation: CGImagePropertyOrientation, now: Date = Date()) -> [PoseSnapshot]? {
        guard shouldRun(at: now) else { return nil }
        return perform(VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: orientation))
    }

    /// Every person in a still image (benchmarks, fixtures). Not throttled.
    func detectAll(in image: CGImage, orientation: CGImagePropertyOrientation = .up) -> [PoseSnapshot] {
        perform(VNImageRequestHandler(cgImage: image, orientation: orientation))
    }

    /// v1 single-person API used by the current `CameraScreen`.
    /// LEGACY – replaced by `detectAll` in GĐ 4.
    func detect(in pixelBuffer: CVPixelBuffer, orientation: CGImagePropertyOrientation) -> PoseSnapshot? {
        detectAll(in: pixelBuffer, orientation: orientation).map { $0.first ?? PoseSnapshot() }
    }

    // MARK: - Private

    private func shouldRun(at now: Date) -> Bool {
        guard now.timeIntervalSince(lastRun) >= minInterval else { return false }
        lastRun = now
        return true
    }

    private func perform(_ handler: VNImageRequestHandler) -> [PoseSnapshot] {
        guard (try? handler.perform([request])) != nil, let observations = request.results else { return [] }
        return observations.compactMap(Self.snapshot(from:))
    }

    private static func snapshot(from observation: VNHumanBodyPoseObservation) -> PoseSnapshot? {
        guard let recognized = try? observation.recognizedPoints(.all) else { return nil }
        var snapshot = PoseSnapshot()
        for (visionJoint, joint) in jointMap {
            guard let point = recognized[visionJoint], point.confidence > 0 else { continue }
            // Vision is normalized with origin bottom-left; flip to top-left y-down.
            snapshot.points[joint] = CGPoint(x: point.location.x, y: 1 - point.location.y)
            snapshot.confidences[joint] = Double(point.confidence)
        }
        return snapshot.points.isEmpty ? nil : snapshot
    }
}
