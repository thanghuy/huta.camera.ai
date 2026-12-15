// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Where a shot mode cuts the person off at the bottom, named by body part.
/// Photography guides advise cutting between joints (not at ankle / knee / wrist), so each
/// point is paired with the coverage the matcher needs to see for it.
enum CropPoint: Equatable {
    /// Head to feet.
    case belowFeet
    /// Head to waist.
    case waist
    /// Face and shoulders.
    case shoulders

    /// The body parts that must be visible for this cut.
    var coverage: BodyCoverage {
        switch self {
        case .belowFeet: .fullBody
        case .waist: .halfBody
        case .shoulders: .headAndShoulders
        }
    }
}
