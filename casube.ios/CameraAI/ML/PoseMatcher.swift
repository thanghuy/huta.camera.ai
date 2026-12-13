import CoreGraphics

// PURE pose-matching logic. No UIKit / AVFoundation / Vision imports — this file
// is the main automated-test surface (see CameraAITests/PoseMatcherTests.swift).
// PoseDetector converts Vision output into these types before calling in.

/// Body joints tracked by the matcher (subset shared by Vision's body-pose request).
enum PoseJoint: String, CaseIterable {
    case nose, neck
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

struct PoseMatchResult: Equatable {
    /// 0…1 similarity after normalization.
    let score: Double
    /// Fraction of reference joints confidently detected live.
    let coverage: Double
    /// Live-person size relative to the reference (1 = same size as reference).
    /// Torso length ratio when neck + hips are visible, else height ratio.
    /// 0 when it cannot be estimated.
    let sizeRatio: Double
    let state: MatchState
    /// Per-joint error for visible reference joints: live↔reference distance
    /// after normalization, in torso lengths (0 = exact, ≥1 = far off).
    var jointErrors: [PoseJoint: Double] = [:]
    /// Actionable next step for the user.
    var guidance: PoseGuidance = .none

    /// 0…100 percent shown in the badge.
    var percent: Int { Int((score * 100).rounded()) }
}

/// Translation- and scale-invariant pose similarity, plus actionable guidance.
///
/// Coordinate convention: every point is in normalized FRAME coordinates as the
/// viewer sees the preview (x → right of the screen, y ↓ down). All "left/right"
/// in shift guidance is therefore SCREEN left/right, not the person's own side.
/// Joint names (`leftWrist` → "tay trái") follow Vision, i.e. the person's
/// anatomical side.
enum PoseMatcher {
    static let minJointConfidence = 0.3
    static let minCoverage = 0.5
    /// Live person must be at least this fraction of the reference size,
    /// otherwise the state is capped at `.far` and guidance is `.moveCloser`.
    static let minSizeRatio = 0.55
    /// Live person bigger than this × reference → too close (`.moveBack`, state capped at `.far`).
    static let maxSizeRatio = 1.35
    /// Moderately too big AND several reference joints missing → most likely
    /// cut off by the frame edges → `.moveBack`.
    static let cutOffSizeRatio = 1.15
    static let cutOffCoverage = 0.85
    /// Minimum visible joints to trust a size estimate when coverage is too low to match.
    static let minJointsForSizeEstimate = 3
    static let closeThreshold = 0.60
    static let perfectThreshold = 0.85
    /// Per-joint distance (torso units) at which a joint contributes 0 to the score.
    static let errorFalloff = 1.5
    /// Anchor (hip center / centroid) offset, in frame fractions, that triggers `.shift`.
    static let shiftThreshold = 0.08
    /// Worst-joint error (torso units) above which `.adjustJoint` is suggested
    /// even when the overall state is already `.perfect`.
    static let jointErrorThreshold = 0.35

    /// How the live person's size compares to the reference.
    enum SizeVerdict: Equatable {
        case ok, tooSmall, tooLarge
    }

    static func match(live: PoseSnapshot, reference: PoseSnapshot) -> PoseMatchResult {
        let refJoints = Set(reference.points.keys)
        guard !refJoints.isEmpty else {
            return PoseMatchResult(score: 0, coverage: 0, sizeRatio: 0, state: .none, guidance: .none)
        }

        let visible: Set<PoseJoint> = refJoints.filter { joint in
            live.points[joint] != nil && live.confidence(of: joint) >= minJointConfidence
        }
        let coverage = Double(visible.count) / Double(refJoints.count)
        let sizeRatio = Self.sizeRatio(live: live, reference: reference, joints: visible)

        guard coverage >= minCoverage,
              let liveNorm = normalize(live, joints: visible),
              let refNorm = normalize(reference, joints: visible) else {
            // Too few joints to score. If the few we do see are much bigger than
            // in the reference, the person is most likely too close / cut off.
            let cutOff = visible.count >= minJointsForSizeEstimate
                && sizeVerdict(sizeRatio: sizeRatio, coverage: coverage) == .tooLarge
            return PoseMatchResult(score: 0, coverage: coverage, sizeRatio: sizeRatio, state: .none,
                                   guidance: cutOff ? PoseGuidance.moveBack : PoseGuidance.none)
        }

        // Mean per-joint similarity in torso-length units.
        var jointErrors: [PoseJoint: Double] = [:]
        var total = 0.0
        for joint in visible {
            guard let a = liveNorm.points[joint], let b = refNorm.points[joint] else { continue }
            let d = Double(hypot(a.x - b.x, a.y - b.y))
            jointErrors[joint] = d
            total += max(0, 1 - d / errorFalloff)
        }
        let score = total / Double(visible.count)

        let verdict = sizeVerdict(sizeRatio: sizeRatio, coverage: coverage)
        let state = Self.state(forScore: score, verdict: verdict)
        let guidance = Self.guidance(live: live, reference: reference, liveNorm: liveNorm, refNorm: refNorm,
                                     visible: visible, jointErrors: jointErrors, verdict: verdict, state: state)
        return PoseMatchResult(score: score, coverage: coverage, sizeRatio: sizeRatio, state: state,
                               jointErrors: jointErrors, guidance: guidance)
    }

    // MARK: - State

    /// Size check shared by the matcher and `MatchSmoother`.
    static func sizeVerdict(sizeRatio: Double, coverage: Double) -> SizeVerdict {
        if sizeRatio < minSizeRatio { return .tooSmall }
        if sizeRatio > maxSizeRatio { return .tooLarge }
        if sizeRatio > cutOffSizeRatio && coverage < cutOffCoverage { return .tooLarge }
        return .ok
    }

    /// Raw (un-smoothed) state. A wrong size caps the state at `.far`; the
    /// guidance tells "wrong size" apart from "wrong pose".
    static func state(forScore score: Double, verdict: SizeVerdict) -> MatchState {
        guard verdict == .ok else { return .far }
        if score >= perfectThreshold { return .perfect }
        if score >= closeThreshold { return .close }
        return .far
    }

    // MARK: - Guidance

    /// Priority: size (closer/back) → shift → adjust worst joint → hold.
    /// (`notDetected` is handled by the caller before scoring.)
    private static func guidance(live: PoseSnapshot, reference: PoseSnapshot,
                                 liveNorm: PoseSnapshot, refNorm: PoseSnapshot,
                                 visible: Set<PoseJoint>, jointErrors: [PoseJoint: Double],
                                 verdict: SizeVerdict, state: MatchState) -> PoseGuidance {
        switch verdict {
        case .tooSmall: return .moveCloser
        case .tooLarge: return .moveBack
        case .ok: break
        }

        // Placement: where the person stands in the frame vs the reference.
        // (dx, dy) = direction the person should move, in frame coords (y down).
        if let liveAnchor = anchor(of: live.points.filter { visible.contains($0.key) }),
           let refAnchor = anchor(of: reference.points.filter { visible.contains($0.key) }) {
            let dx = Double(refAnchor.x - liveAnchor.x)
            let dy = Double(refAnchor.y - liveAnchor.y)
            if max(abs(dx), abs(dy)) > shiftThreshold {
                return .shifting(dx: dx, dy: dy)
            }
        }

        // Shape: worst joint (deterministic tie-break by PoseJoint order).
        var worst: (joint: PoseJoint, error: Double)?
        for joint in PoseJoint.allCases {
            guard let error = jointErrors[joint] else { continue }
            if worst == nil || error > worst!.error { worst = (joint, error) }
        }
        if let worst, worst.error > jointErrorThreshold || state != .perfect,
           let livePoint = liveNorm.points[worst.joint],
           let refPoint = refNorm.points[worst.joint] {
            let fix = correction(for: worst.joint, live: livePoint, reference: refPoint)
            return .adjusting(worst.joint, fix)
        }
        return .hold
    }

    /// Which way a joint should move to reach the reference, from its
    /// normalized (hip-anchored, torso-scaled) positions.
    static func correction(for joint: PoseJoint, live: CGPoint, reference: CGPoint) -> PoseGuidance.JointCorrection {
        let dx = reference.x - live.x
        let dy = reference.y - live.y
        if abs(dy) >= abs(dx) {
            return dy < 0 ? .raise : .lower // y points down
        }
        if joint.isLimb {
            // Arms/legs: horizontal moves read better as "open / close" than
            // screen left/right. Normalized x is relative to the body midline.
            return abs(reference.x) > abs(live.x) ? .extend : .tuck
        }
        return dx < 0 ? .left : .right
    }

    // MARK: - Normalization

    /// Hip center if both hips are present, else centroid.
    private static func anchor(of pts: [PoseJoint: CGPoint]) -> CGPoint? {
        guard !pts.isEmpty else { return nil }
        if let lh = pts[.leftHip], let rh = pts[.rightHip] {
            return CGPoint(x: (lh.x + rh.x) / 2, y: (lh.y + rh.y) / 2)
        }
        let sum = pts.values.reduce(CGPoint.zero) { CGPoint(x: $0.x + $1.x, y: $0.y + $1.y) }
        return CGPoint(x: sum.x / CGFloat(pts.count), y: sum.y / CGFloat(pts.count))
    }

    /// Neck → hip-center distance, if all three joints are present.
    private static func torsoLength(_ pts: [PoseJoint: CGPoint]) -> CGFloat? {
        guard let neck = pts[.neck], let lh = pts[.leftHip], let rh = pts[.rightHip] else { return nil }
        let hipCenter = CGPoint(x: (lh.x + rh.x) / 2, y: (lh.y + rh.y) / 2)
        return hypot(neck.x - hipCenter.x, neck.y - hipCenter.y)
    }

    /// Translates the pose so its anchor (hip center, else centroid) is at the
    /// origin and scales by torso length (neck→hip center, else bbox diagonal).
    private static func normalize(_ pose: PoseSnapshot, joints: Set<PoseJoint>) -> PoseSnapshot? {
        let pts = pose.points.filter { joints.contains($0.key) }
        guard pts.count >= 2, let anchor = anchor(of: pts) else { return nil }

        var scale: CGFloat = torsoLength(pts) ?? 0
        if scale < 0.0001 {
            let xs = pts.values.map(\.x), ys = pts.values.map(\.y)
            scale = hypot((xs.max()! - xs.min()!), (ys.max()! - ys.min()!)) / 2
        }
        guard scale > 0.0001 else { return nil }

        var result = PoseSnapshot()
        for (joint, p) in pts {
            result.points[joint] = CGPoint(x: (p.x - anchor.x) / scale, y: (p.y - anchor.y) / scale)
        }
        return result
    }

    /// Live size relative to the reference over the same joints. Uses torso
    /// length when available (robust to arm/leg pose), else vertical extent
    /// (bbox diagonal when the reference joints are nearly horizontal).
    /// Returns 0 when it can't be estimated (fewer than 2 joints).
    private static func sizeRatio(live: PoseSnapshot, reference: PoseSnapshot, joints: Set<PoseJoint>) -> Double {
        guard joints.count >= 2 else { return 0 }
        let livePts = live.points.filter { joints.contains($0.key) }
        let refPts = reference.points.filter { joints.contains($0.key) }

        if let liveTorso = torsoLength(livePts), let refTorso = torsoLength(refPts), refTorso > 0.0001 {
            return Double(liveTorso / refTorso)
        }
        let refExtent = extent(of: refPts)
        let liveExtent = extent(of: livePts)
        if refExtent.height >= 0.05 {
            return Double(liveExtent.height / refExtent.height)
        }
        return Double(liveExtent.diagonal / max(refExtent.diagonal, 0.0001))
    }

    /// Height and bbox diagonal of the given points in frame coordinates.
    private static func extent(of pts: [PoseJoint: CGPoint]) -> (height: CGFloat, diagonal: CGFloat) {
        let xs = pts.values.map(\.x), ys = pts.values.map(\.y)
        guard let minX = xs.min(), let maxX = xs.max(),
              let minY = ys.min(), let maxY = ys.max() else { return (0, 0) }
        return (maxY - minY, hypot(maxX - minX, maxY - minY))
    }
}
