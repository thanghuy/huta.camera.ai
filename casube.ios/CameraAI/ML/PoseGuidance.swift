import CoreGraphics

// SHARED CONTRACT between the engine, overlay and pipeline work streams.
// PURE logic — no UIKit / AVFoundation / Vision imports.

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
        case shift(dx: Double, dy: Double)
        /// A specific joint is the worst offender.
        case adjustJoint(PoseJoint)
        /// Everything matches.
        case hold
    }

    var kind: Kind
    var hint: String

    static let none = PoseGuidance(kind: .notDetected, hint: "Di chuyển vào khung hình")
}

/// Smooths per-frame results so state/percent don't flicker.
/// Contract: `update` is called once per detected frame (on any one thread,
/// never concurrently) and returns the result the UI should show.
struct MatchSmoother {
    init() {}

    mutating func update(_ result: PoseMatchResult) -> PoseMatchResult {
        result // TODO(engine): real smoothing + hysteresis
    }

    mutating func reset() {}
}
