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
}
