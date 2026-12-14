import SwiftUI

/// Layer 1 — RAW colors, named by hue + tone (50 = lightest … 970 = darkest).
/// Values are exact hexes from `design-reference/Camera.AI - standalone.html`.
///
/// Views must NOT use `Palette` directly — use the semantic `AppColor` layer.
/// To retheme, change which palette entry an `AppColor` role points to.
enum Palette {
    // MARK: Yellow (brand)
    static let yellow50 = Color(hex: 0xFFF7DE)
    static let yellow100 = Color(hex: 0xFFF3D0)
    static let yellow200 = Color(hex: 0xFFE8AE)
    static let yellow300 = Color(hex: 0xFFE59B)
    static let yellow400 = Color(hex: 0xFFDA7A)
    static let yellow500 = Color(hex: 0xFFC72C)
    static let yellow600 = Color(hex: 0xF0AE00)

    // MARK: Sand (warm light neutrals)
    static let sand50 = Color(hex: 0xF9F7F0)
    static let sand100 = Color(hex: 0xF4F1E8)
    static let sand150 = Color(hex: 0xF1EEE4)
    static let sand200 = Color(hex: 0xE3DFD2)
    static let sand300 = Color(hex: 0xC9C3B6)
    static let sand400 = Color(hex: 0x9A9488)
    static let sand500 = Color(hex: 0x8A8372)
    static let sand700 = Color(hex: 0x58544D)

    // MARK: Charcoal (warm darks)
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

    // MARK: Status hues (match states)
    static let red300 = Color(hex: 0xF4958C)
    static let red500 = Color(hex: 0xE2574C)
    static let green300 = Color(hex: 0x8FE3AE)
    static let green500 = Color(hex: 0x3FB873)

    // MARK: Pure
    static let white = Color.white
    static let black = Color.black

    // MARK: Placeholder photo thumbnails (PhotoLibrarySheet stub grid)
    static let placeholderThumbs: [Color] = [
        Color(hex: 0xD9CBB0), Color(hex: 0x8FA6A1), Color(hex: 0xC6B4D6),
        Color(hex: 0xB7C9E0), Color(hex: 0xE0B7A6), Color(hex: 0xA9C0A0),
        Color(hex: 0xD6C6E8), Color(hex: 0xC9D6A6), Color(hex: 0xB0C9D9),
    ]
}

extension Color {
    /// Color from a 0xRRGGBB literal. Only `Theme/` may call this.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
