import SwiftUI

/// Layer 1 — RAW colors, named by hue + tone (50 = lightest … 970 = darkest).
/// Values are the exact hexes of the design (v2: `docs/plan-new-flow-v2.md`, appendix B.1).
/// Translucency is applied in `AppColor` with `.opacity(...)`.
///
/// Views must NOT use `Palette` directly — use the semantic `AppColor` layer.
/// To retheme, change which palette entry an `AppColor` role points to.
enum Palette {
    // MARK: Yellow (brand accent)
    static let yellow300 = Color(hex: 0xFFE59B)
    static let yellow500 = Color(hex: 0xFFC72C)

    // MARK: Ink (warm near-blacks)
    static let ink900 = Color(hex: 0x1A1A16)
    static let ink930 = Color(hex: 0x151513)

    // MARK: Graphite (cool darks of the v2 dark theme)
    static let graphite800 = Color(hex: 0x2C2C2E)
    static let graphite900 = Color(hex: 0x1C1C1E)

    // MARK: Light neutrals
    static let mist100 = Color(hex: 0xF2F2F2)
    static let mist200 = Color(hex: 0xE5E5EA)

    // MARK: Stone (warm greys — "nobody detected")
    static let stone300 = Color(hex: 0xA8A296)
    static let stone500 = Color(hex: 0x7A746A)

    // MARK: Status hues (match states, warnings)
    static let red300 = Color(hex: 0xF4958C)
    static let red500 = Color(hex: 0xE2574C)
    static let green300 = Color(hex: 0xA6EEC2)
    static let green500 = Color(hex: 0x5FD68F)
    static let amber300 = Color(hex: 0xFFD08A)
    static let amber500 = Color(hex: 0xF5A623)

    // MARK: Pure
    static let white = Color.white
    static let black = Color.black

    // MARK: - LEGACY (v1 light theme) – xoá ở GĐ 8
    static let yellow50 = Color(hex: 0xFFF7DE)
    static let yellow100 = Color(hex: 0xFFF3D0)
    static let yellow200 = Color(hex: 0xFFE8AE)
    static let yellow400 = Color(hex: 0xFFDA7A)
    static let yellow600 = Color(hex: 0xF0AE00)
    static let sand50 = Color(hex: 0xF9F7F0)
    static let sand150 = Color(hex: 0xF1EEE4)
    static let sand200 = Color(hex: 0xE3DFD2)
    static let sand500 = Color(hex: 0x8A8372)
    static let sand700 = Color(hex: 0x58544D)
    static let charcoal700 = Color(hex: 0x32302A)
    static let charcoal750 = Color(hex: 0x302E28)
    static let charcoal800 = Color(hex: 0x2A2A24)
    static let charcoal850 = Color(hex: 0x1E1E1C)
    static let charcoal900 = Color(hex: 0x1A1A16)
    static let charcoal910 = Color(hex: 0x1A1916)
    static let charcoal930 = Color(hex: 0x151513)
    static let charcoal950 = Color(hex: 0x0E0E0C)
    static let charcoal960 = Color(hex: 0x0B0B0C)
    static let charcoal970 = Color(hex: 0x0A0A08)
    static let placeholderThumbs: [Color] = [
        Color(hex: 0xD9CBB0), Color(hex: 0x8FA6A1), Color(hex: 0xC6B4D6),
        Color(hex: 0xB7C9E0), Color(hex: 0xE0B7A6), Color(hex: 0xA9C0A0),
        Color(hex: 0xD6C6E8), Color(hex: 0xC9D6A6), Color(hex: 0xB0C9D9),
    ]
}
