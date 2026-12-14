import SwiftUI

/// Capture modes. `nhom` (group) is UI-only — no real multi-person scoring in the MVP.
enum CameraMode: String, CaseIterable, Identifiable {
    case nguoi, can, nhom

    var id: String { rawValue }

    var label: LocalizedStringKey {
        switch self {
        case .nguoi: L10n.Mode.person
        case .can: L10n.Mode.closeUp
        case .nhom: L10n.Mode.group
        }
    }

    /// Silhouette layout per mode, mirroring the mockup FRAMES table.
    var figureViewBox: CGRect {
        switch self {
        case .nguoi, .nhom: CGRect(x: 0, y: 0, width: 200, height: 360)
        case .can: CGRect(x: 45, y: 0, width: 110, height: 165) // face crop
        }
    }

    var figureSize: CGSize {
        switch self {
        case .nguoi: Sizes.Silhouette.person
        case .can: Sizes.Silhouette.closeUp
        case .nhom: Sizes.Silhouette.group
        }
    }

    var figureCount: Int { self == .nhom ? 3 : 1 }
    var figureGap: CGFloat { self == .nhom ? Sizes.Silhouette.groupGap : 0 }
}
