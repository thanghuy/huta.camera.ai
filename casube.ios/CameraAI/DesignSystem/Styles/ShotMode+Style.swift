import SwiftUI

/// Display copy for shot modes (strip above the shutter, onboarding list, review subtitle).
/// The text itself is in the mode's `ShotSpec` row (catalog keys, Vietnamese source).
extension ShotMode {
    /// Uppercase name ("TOÀN THÂN").
    var label: LocalizedStringKey { LocalizedStringKey(spec.label) }

    /// One-line description ("Cả người, từ đầu tới chân").
    var detail: LocalizedStringKey { LocalizedStringKey(spec.detail) }
}

extension ModeGlyph {
    /// The SF Symbol drawn in the mode's chip.
    var symbol: String {
        switch self {
        case .landscape: Icon.glyphLandscape
        case .standing: Icon.glyphStanding
        case .halfBody: Icon.glyphHalfBody
        case .face: Icon.glyphFace
        case .seated: Icon.glyphSeated
        case .leftThird: Icon.glyphLeftThird
        case .rightThird: Icon.glyphRightThird
        case .personInScene: Icon.glyphPersonInScene
        case .pair: Icon.glyphPair
        case .crowd: Icon.glyphCrowd
        }
    }
}

extension ShotMode {
    /// The SF Symbol drawn in the mode's chip.
    var symbol: String { spec.glyph.symbol }
}
