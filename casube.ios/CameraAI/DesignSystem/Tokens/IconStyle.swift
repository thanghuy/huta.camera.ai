import SwiftUI

/// SF Symbol sizes. Off-scale design sizes snap to the nearest step (13 → 14, 15 → 16,
/// 17 → 18, 30 → 28).
enum IconSize {
    static let xs: CGFloat = 10
    static let sm: CGFloat = 12
    static let md: CGFloat = 14
    static let lg: CGFloat = 16
    static let xl: CGFloat = 18
    static let xxl: CGFloat = 20
    static let xxxl: CGFloat = 22
    static let hero: CGFloat = 28
    /// Illustration glyph inside the 120pt permission badge.
    static let badge: CGFloat = 52
}

/// A named SF Symbol style: point size + weight. Apply with `.iconStyle(.topBar)`.
struct IconStyle {
    let size: CGFloat
    var weight: Font.Weight = .regular

    var font: Font { .system(size: size, weight: weight) }
}

extension IconStyle {
    /// Disclosure chevron next to a value ("4:3 ⌄").
    static let chevron = IconStyle(size: IconSize.xs, weight: .bold)
    /// Small glyphs in pills and notes (saved ✓, match pill).
    static let pill = IconStyle(size: IconSize.sm, weight: .semibold)
    /// Status-pill state icon (! × ✓ sun) and onboarding step rows.
    static let status = IconStyle(size: IconSize.md, weight: .semibold)
    /// Arrow inside primary buttons, menu-row icons.
    static let button = IconStyle(size: IconSize.lg, weight: .semibold)
    /// 34pt round top-bar buttons, review header buttons.
    static let topBar = IconStyle(size: IconSize.xl, weight: .medium)
    /// Onboarding feature tiles; the share glyph in "CHIA SẺ".
    static let feature = IconStyle(size: IconSize.xxl, weight: .medium)
    /// 50pt buttons beside the shutter (gallery, flip).
    static let sideButton = IconStyle(size: IconSize.xxxl, weight: .medium)
    /// Four "come closer" arrows inside the guide frame.
    static let guide = IconStyle(size: IconSize.xxxl, weight: .bold)
    /// The single bobbing "move this way" arrow on the guide frame's edge.
    static let guideNudge = IconStyle(size: IconSize.hero, weight: .bold)
    /// Checkmark in the shutter core when matched.
    static let shutterCheck = IconStyle(size: IconSize.xxxl, weight: .bold)
    /// Checkmark on toggled menu rows.
    static let menuCheck = IconStyle(size: IconSize.lg, weight: .bold)
    /// Glyph in the 44pt circle beside a bottom-sheet title.
    static let sheetBadge = IconStyle(size: IconSize.xxxl, weight: .medium)
    /// Dialog / sheet illustration glyphs.
    static let hero = IconStyle(size: IconSize.hero, weight: .semibold)
    /// Permission / denied illustration.
    static let badge = IconStyle(size: IconSize.badge, weight: .regular)

    // MARK: - LEGACY (v1 names) – xoá ở GĐ 8
    static let control = IconStyle(size: IconSize.sm, weight: .bold)
    static let inline = IconStyle(size: IconSize.sm, weight: .medium)
    static let toolbar = IconStyle(size: IconSize.lg, weight: .medium)
}
