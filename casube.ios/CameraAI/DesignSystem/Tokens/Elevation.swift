import SwiftUI

/// Named drop shadows. Apply with `.elevation(.popover)`.
/// CSS `0 8px 24px` ≈ SwiftUI `radius: 12, y: 8` (SwiftUI radius ≈ half the CSS blur).
/// Thin rings that design specs list next to shadows (toast accent ring, card ring,
/// selected-row inset, match glow) are strokes, drawn by the component with
/// `Sizes.Stroke` + an `AppColor` ring color.
/// (Not called `ShadowStyle` — SwiftUI already has a type with that name.)
struct Elevation {
    let color: Color
    let radius: CGFloat
    var x: CGFloat = 0
    var y: CGFloat = 0
}

extension Elevation {
    /// Floating menus (aspect ratio, "…").
    static let popover = Elevation(color: AppColor.Overlay.shadow, radius: 12, y: 8)
    /// Hint toast over the preview.
    static let toast = Elevation(color: AppColor.Overlay.shadow, radius: 12, y: 8)
    /// Guide arrow on the frame edge (CSS `drop-shadow(0 0 3px)`).
    static let arrow = Elevation(color: AppColor.Overlay.arrowShadow, radius: 1.5)
    /// Onboarding illustration card.
    static let card = Elevation(color: AppColor.Overlay.shadowStrong, radius: 24, y: 24)

    // LEGACY (v1 name) – xoá ở GĐ 8
    static let menu = popover
}
