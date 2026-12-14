import SwiftUI

/// Display copy for shot modes (strip above the shutter, onboarding list, review subtitle).
extension ShotMode {
    /// Uppercase name ("TOÀN THÂN").
    var label: LocalizedStringKey {
        switch self {
        case .free: L10n.ShotMode.free
        case .fullBody: L10n.ShotMode.fullBody
        case .halfBody: L10n.ShotMode.halfBody
        case .closeUp: L10n.ShotMode.closeUp
        case .couple: L10n.ShotMode.couple
        case .group: L10n.ShotMode.group
        }
    }

    /// One-line description ("Cả người, từ đầu tới chân").
    var detail: LocalizedStringKey {
        switch self {
        case .free: L10n.ShotMode.Detail.free
        case .fullBody: L10n.ShotMode.Detail.fullBody
        case .halfBody: L10n.ShotMode.Detail.halfBody
        case .closeUp: L10n.ShotMode.Detail.closeUp
        case .couple: L10n.ShotMode.Detail.couple
        case .group: L10n.ShotMode.Detail.group
        }
    }
}
