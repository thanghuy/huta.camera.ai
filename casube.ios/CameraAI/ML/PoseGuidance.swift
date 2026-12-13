import CoreGraphics

// SHARED CONTRACT between the engine, overlay and pipeline work streams.
// PURE logic — no UIKit / AVFoundation / Vision imports.
//
// Direction conventions (see also `PoseMatcher`):
// - Positions are normalized FRAME coordinates as the viewer sees the preview:
//   x grows to the RIGHT of the screen, y grows DOWN.
// - Shift hints ("Dịch sang trái/phải") are SCREEN left/right — what the
//   person holding/looking at the phone sees — never the subject's own side.
// - Joint names ("tay trái", "chân phải") are the subject's ANATOMICAL side,
//   as reported by Vision.

/// What the user should do next, derived from real match data.
/// `hint` is the Vietnamese sentence shown in the viewfinder pill.
struct PoseGuidance: Equatable {
    enum Kind: Equatable {
        /// Nobody / too few joints detected.
        case notDetected
        /// Person too small in frame → move closer.
        case moveCloser
        /// Person too large / cut off → step back.
        case moveBack
        /// Horizontal / vertical placement off (direction in frame coords, y down).
        /// (dx, dy) is the direction the person should move on screen:
        /// dx < 0 → move left, dx > 0 → move right, dy < 0 → up, dy > 0 → down.
        case shift(dx: Double, dy: Double)
        /// A specific joint is the worst offender.
        case adjustJoint(PoseJoint)
        /// Everything matches.
        case hold
    }

    var kind: Kind
    var hint: String

    static let none = PoseGuidance(kind: .notDetected, hint: GuidanceText.notDetected)
    static let moveCloser = PoseGuidance(kind: .moveCloser, hint: GuidanceText.moveCloser)
    static let moveBack = PoseGuidance(kind: .moveBack, hint: GuidanceText.moveBack)
    static let hold = PoseGuidance(kind: .hold, hint: GuidanceText.hold)

    /// Shift guidance; the hint names the dominant axis.
    static func shifting(dx: Double, dy: Double) -> PoseGuidance {
        PoseGuidance(kind: .shift(dx: dx, dy: dy), hint: GuidanceText.shift(dx: dx, dy: dy))
    }

    /// Adjust-one-joint guidance.
    static func adjusting(_ joint: PoseJoint, _ correction: PoseGuidance.JointCorrection) -> PoseGuidance {
        PoseGuidance(kind: .adjustJoint(joint), hint: GuidanceText.adjust(joint, correction))
    }
}

extension PoseGuidance {
    /// Which way a joint should move to reach the reference pose.
    /// `left`/`right` are screen directions; `extend`/`tuck` mean away from /
    /// toward the body midline (used for arms and legs).
    enum JointCorrection: Equatable {
        case raise, lower, left, right, extend, tuck
    }
}

extension PoseJoint {
    /// Coarse body part a joint belongs to (drives hint wording).
    enum BodyPart: Equatable {
        case head, torso, shoulder, arm, hip, leg
    }

    var bodyPart: BodyPart {
        switch self {
        case .nose: return .head
        case .neck: return .torso
        case .leftShoulder, .rightShoulder: return .shoulder
        case .leftElbow, .rightElbow, .leftWrist, .rightWrist: return .arm
        case .leftHip, .rightHip: return .hip
        case .leftKnee, .rightKnee, .leftAnkle, .rightAnkle: return .leg
        }
    }

    /// Arms and legs (elbow, wrist, knee, ankle).
    var isLimb: Bool { bodyPart == .arm || bodyPart == .leg }

    /// Subject's anatomical side, nil for midline joints.
    var isLeftSide: Bool? {
        switch self {
        case .nose, .neck: return nil
        case .leftShoulder, .leftElbow, .leftWrist, .leftHip, .leftKnee, .leftAnkle: return true
        case .rightShoulder, .rightElbow, .rightWrist, .rightHip, .rightKnee, .rightAnkle: return false
        }
    }
}

/// ALL user-facing guidance strings live here so they can be tuned in one place.
enum GuidanceText {
    static let notDetected = "Di chuyển vào khung hình"
    static let moveCloser = "Tiến lại gần hơn"
    static let moveBack = "Lùi ra xa một chút"
    static let shiftLeft = "Dịch sang trái một chút"
    static let shiftRight = "Dịch sang phải một chút"
    static let shiftUp = "Lên cao hơn một chút"
    static let shiftDown = "Hạ thấp xuống một chút"
    /// Shown when the (smoothed) state is `.perfect` — auto-capture is running.
    static let hold = "Giữ nguyên! Đang chụp..."
    /// Shown for `.hold` guidance while the smoothed state is not yet `.perfect`.
    static let holdSteady = "Giữ nguyên tư thế"

    static func side(_ joint: PoseJoint) -> String {
        guard let isLeft = joint.isLeftSide else { return "" }
        return isLeft ? "trái" : "phải"
    }

    /// Precise Vietnamese joint name, e.g. "cổ tay phải", "đầu gối trái".
    static func jointName(_ joint: PoseJoint) -> String {
        switch joint {
        case .nose: return "đầu"
        case .neck: return "cổ"
        case .leftShoulder, .rightShoulder: return "vai \(side(joint))"
        case .leftElbow, .rightElbow: return "khuỷu tay \(side(joint))"
        case .leftWrist, .rightWrist: return "cổ tay \(side(joint))"
        case .leftHip, .rightHip: return "hông \(side(joint))"
        case .leftKnee, .rightKnee: return "đầu gối \(side(joint))"
        case .leftAnkle, .rightAnkle: return "cổ chân \(side(joint))"
        }
    }

    /// Screen-perspective shift hint for the dominant axis of (dx, dy).
    static func shift(dx: Double, dy: Double) -> String {
        if abs(dx) >= abs(dy) {
            return dx < 0 ? shiftLeft : shiftRight
        }
        return dy < 0 ? shiftUp : shiftDown
    }

    /// Natural hint for moving one joint. Arms/legs are named as a whole limb
    /// ("tay phải") because that reads better than "cổ tay phải".
    static func adjust(_ joint: PoseJoint, _ correction: PoseGuidance.JointCorrection) -> String {
        let s = side(joint)
        switch joint.bodyPart {
        case .arm:
            switch correction {
            case .raise: return "Nâng tay \(s) lên"
            case .lower: return "Hạ tay \(s) xuống"
            case .extend: return "Duỗi tay \(s) ra"
            case .tuck: return "Thu tay \(s) vào"
            case .left: return "Đưa tay \(s) sang trái"
            case .right: return "Đưa tay \(s) sang phải"
            }
        case .leg:
            switch correction {
            case .raise: return "Nâng chân \(s) lên"
            case .lower: return "Hạ chân \(s) xuống"
            case .extend: return "Bước chân \(s) rộng hơn"
            case .tuck: return "Khép chân \(s) vào"
            case .left: return "Đưa chân \(s) sang trái"
            case .right: return "Đưa chân \(s) sang phải"
            }
        case .shoulder:
            switch correction {
            case .raise: return "Nâng vai \(s) lên"
            case .lower: return "Hạ vai \(s) xuống"
            case .left, .tuck: return "Nghiêng người sang trái một chút"
            case .right, .extend: return "Nghiêng người sang phải một chút"
            }
        case .hip:
            switch correction {
            case .raise: return "Nâng hông lên một chút"
            case .lower: return "Hạ hông xuống một chút"
            case .left, .tuck: return "Đẩy hông sang trái một chút"
            case .right, .extend: return "Đẩy hông sang phải một chút"
            }
        case .head:
            switch correction {
            case .raise: return "Ngẩng đầu lên một chút"
            case .lower: return "Cúi đầu xuống một chút"
            case .left, .tuck: return "Nghiêng đầu sang trái một chút"
            case .right, .extend: return "Nghiêng đầu sang phải một chút"
            }
        case .torso:
            switch correction {
            case .raise: return "Đứng thẳng lên"
            case .lower: return "Hơi cúi người xuống"
            case .left, .tuck: return "Nghiêng người sang trái một chút"
            case .right, .extend: return "Nghiêng người sang phải một chút"
            }
        }
    }
}

/// Smooths per-frame results so state/percent don't flicker.
/// Contract: `update` is called once per detected frame (on any one thread,
/// never concurrently) and returns the result the UI should show.
///
/// - score and sizeRatio: exponential moving average.
/// - state: recomputed from the smoothed score with hysteresis (enter/leave
///   thresholds differ), capped at `.far` when the smoothed size is wrong.
/// - `.none`: only after `missesBeforeNone` consecutive `.none` frames.
/// - guidance: latest frame's, but a new hint must persist for
///   `framesBeforeHintChange` frames before it replaces the shown one.
struct MatchSmoother {
    static let scoreAlpha = 0.35
    static let sizeAlpha = 0.35
    static let perfectEnter = PoseMatcher.perfectThreshold // 0.85
    static let perfectExit = 0.80
    static let closeEnter = PoseMatcher.closeThreshold // 0.60
    static let closeExit = 0.55
    static let missesBeforeNone = 2
    static let framesBeforeHintChange = 2

    private var smoothedScore: Double?
    private var smoothedSize: Double?
    /// Hysteresis state from the score alone (before the size cap).
    private var scoreState: MatchState = .none
    private var misses = 0
    private var lastOutput: PoseMatchResult?
    private var shownGuidance: PoseGuidance = .none
    private var pendingHint: String?
    private var pendingCount = 0

    init() {}

    mutating func update(_ result: PoseMatchResult) -> PoseMatchResult {
        if result.state == .none {
            misses += 1
            if misses < Self.missesBeforeNone, let lastOutput {
                return lastOutput // tolerate a single dropped frame
            }
            smoothedScore = nil
            smoothedSize = nil
            scoreState = .none
            lastOutput = nil
            // State changed to .none: show the new guidance right away.
            shownGuidance = result.guidance
            pendingHint = nil
            pendingCount = 0
            return PoseMatchResult(score: result.score, coverage: result.coverage,
                                   sizeRatio: result.sizeRatio, state: .none,
                                   jointErrors: result.jointErrors,
                                   guidance: result.guidance)
        }
        misses = 0

        let score = Self.ema(smoothedScore, result.score, alpha: Self.scoreAlpha)
        let size = Self.ema(smoothedSize, result.sizeRatio, alpha: Self.sizeAlpha)
        smoothedScore = score
        smoothedSize = size

        scoreState = Self.hysteresisState(previous: scoreState, score: score)
        let verdict = PoseMatcher.sizeVerdict(sizeRatio: size, coverage: result.coverage)
        let state: MatchState = verdict == .ok ? scoreState : .far

        var guidance = debounced(result.guidance)
        if guidance.kind == .hold {
            guidance.hint = state == .perfect ? GuidanceText.hold : GuidanceText.holdSteady
        }

        let output = PoseMatchResult(score: score, coverage: result.coverage, sizeRatio: size,
                                     state: state, jointErrors: result.jointErrors, guidance: guidance)
        lastOutput = output
        return output
    }

    mutating func reset() {
        self = MatchSmoother()
    }

    /// Next state given the previous one and the smoothed score.
    /// Enter perfect at ≥ perfectEnter, leave only below perfectExit;
    /// enter close at ≥ closeEnter, leave only below closeExit.
    static func hysteresisState(previous: MatchState, score: Double) -> MatchState {
        switch previous {
        case .perfect:
            if score >= perfectExit { return .perfect }
            return score >= closeExit ? .close : .far
        case .close:
            if score >= perfectEnter { return .perfect }
            return score >= closeExit ? .close : .far
        case .far, .none:
            if score >= perfectEnter { return .perfect }
            return score >= closeEnter ? .close : .far
        }
    }

    private static func ema(_ previous: Double?, _ value: Double, alpha: Double) -> Double {
        guard let previous else { return value }
        return previous + alpha * (value - previous)
    }

    /// Returns the guidance to show: same hint → refresh immediately; a
    /// different hint must repeat for `framesBeforeHintChange` frames first.
    /// Leaving `.notDetected` is immediate (the person just appeared).
    private mutating func debounced(_ guidance: PoseGuidance) -> PoseGuidance {
        if guidance.hint == shownGuidance.hint || shownGuidance.kind == .notDetected {
            shownGuidance = guidance
            pendingHint = nil
            pendingCount = 0
            return shownGuidance
        }
        if pendingHint == guidance.hint {
            pendingCount += 1
        } else {
            pendingHint = guidance.hint
            pendingCount = 1
        }
        if pendingCount >= Self.framesBeforeHintChange {
            shownGuidance = guidance
            pendingHint = nil
            pendingCount = 0
        }
        return shownGuidance
    }
}
