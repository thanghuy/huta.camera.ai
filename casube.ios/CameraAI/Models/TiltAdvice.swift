// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// What is wrong with how the phone is held, if anything — the camera's own angle, as
/// opposed to where the person stands in the frame.
struct TiltAdvice: Equatable {
    enum Issue: Equatable {
        /// The phone is turned clockwise from level: the horizon runs downhill to the right.
        case turnedClockwise
        /// The phone is turned counter-clockwise from level.
        case turnedCounterClockwise
        /// The lens points too far up for this shot (looking up at the person).
        case aimedTooHigh
        /// The lens points too far down for this shot (looking down at the person).
        case aimedTooLow
    }

    /// The most important problem, or nil when the phone is held well.
    var issue: Issue?
    /// Far enough off that AUTO should not fire: the photo would come out tilted or distorted.
    var blocksAuto: Bool

    static let fine = TiltAdvice(issue: nil, blocksAuto: false)
}
