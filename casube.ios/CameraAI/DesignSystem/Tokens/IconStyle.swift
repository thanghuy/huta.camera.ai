import SwiftUI

/// SF Symbol sizes. Off-scale sizes snap to the nearest step (9 → 10, 13 → 14,
/// 15 → 16, 17/20 → 18).
enum IconSize {
    static let xs: CGFloat = 10
    static let sm: CGFloat = 12
    static let md: CGFloat = 14
    static let lg: CGFloat = 16
    static let xl: CGFloat = 18
    static let hero: CGFloat = 28
}

/// A named SF Symbol style: point size + weight. Apply with `.iconStyle(.toolbar)`.
struct IconStyle {
    let size: CGFloat
    var weight: Font.Weight = .regular

    var font: Font { .system(size: size, weight: weight) }
}

extension IconStyle {
    /// Disclosure chevron next to a value.
    static let chevron = IconStyle(size: IconSize.xs, weight: .bold)
    /// Close (xmark) / confirm (checkmark) glyphs.
    static let control = IconStyle(size: IconSize.sm, weight: .bold)
    /// Icon inline with label-size text, or over a thumbnail.
    static let inline = IconStyle(size: IconSize.sm, weight: .medium)
    /// Icon inside a small square button (photo-library thumb).
    static let button = IconStyle(size: IconSize.md, weight: .medium)
    /// Top bar and round action buttons.
    static let toolbar = IconStyle(size: IconSize.lg, weight: .medium)
    /// Viewfinder direction arrows.
    static let guide = IconStyle(size: IconSize.xl, weight: .bold)
    /// Large empty-state glyph.
    static let hero = IconStyle(size: IconSize.hero)
}
