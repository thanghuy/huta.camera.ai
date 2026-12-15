// PURE — no UIKit / SwiftUI / AVFoundation / Vision / CoreMotion imports (unit-tested).

/// Judges the phone's angle from gravity: a tilted horizon, and a lens aimed too high or
/// too low for the shot. The motion service converts sensor data to these two angles, already
/// corrected for how the phone is held (portrait or sideways).
///
/// - `rollDegrees`: 0 = level, positive = the phone turned clockwise (seen from behind it).
/// - `pitchDegrees`: 0 = lens pointing at the horizon, positive = pointing up.
enum TiltAdvisor {
    /// Starting values — tune on a real device.
    enum Tuning {
        /// Roll within this many degrees is level.
        static let rollTolerance = 3.0
        /// Roll beyond this stops AUTO.
        static let rollBlocksAuto = 6.0
        /// Pitch beyond the range by more than this stops AUTO.
        static let pitchBlocksAutoMargin = 8.0
        /// Pointing steeper than this (up or down) isn't a shot of a person at all
        /// (phone flat on a table, aimed at the ceiling): no advice.
        static let notShootingPitch = 60.0
    }

    /// Comfortable lens angle per shot: a little upward lengthens the legs of a full-body
    /// shot, while looking down at a face or up its nostrils flatters nobody.
    static func pitchRange(for coverage: BodyCoverage) -> ClosedRange<Double> {
        switch coverage {
        case .fullBody: -4...12
        case .halfBody: -10...10
        case .headAndShoulders: -15...5
        }
    }

    /// `coverage` is nil for the free mode: only the horizon is checked.
    static func advise(rollDegrees: Double, pitchDegrees: Double, coverage: BodyCoverage?) -> TiltAdvice {
        // Roll comes first: a tilted horizon spoils every photo.
        if abs(rollDegrees) > Tuning.rollTolerance {
            return TiltAdvice(
                issue: rollDegrees > 0 ? .turnedClockwise : .turnedCounterClockwise,
                blocksAuto: abs(rollDegrees) > Tuning.rollBlocksAuto
            )
        }
        guard let coverage, abs(pitchDegrees) <= Tuning.notShootingPitch else { return .fine }
        let range = pitchRange(for: coverage)
        if pitchDegrees > range.upperBound {
            return TiltAdvice(issue: .aimedTooHigh, blocksAuto: pitchDegrees - range.upperBound > Tuning.pitchBlocksAutoMargin)
        }
        if pitchDegrees < range.lowerBound {
            return TiltAdvice(issue: .aimedTooLow, blocksAuto: range.lowerBound - pitchDegrees > Tuning.pitchBlocksAutoMargin)
        }
        return .fine
    }
}
