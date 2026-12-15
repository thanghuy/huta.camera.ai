import SwiftUI

/// Display copy for shot modes (strip above the shutter, onboarding list, review subtitle).
/// The text itself is in the mode's `ShotSpec` row (catalog keys, Vietnamese source).
extension ShotMode {
    /// Uppercase name ("TOÀN THÂN").
    var label: LocalizedStringKey { LocalizedStringKey(spec.label) }

    /// One-line description ("Cả người, từ đầu tới chân").
    var detail: LocalizedStringKey { LocalizedStringKey(spec.detail) }
}
