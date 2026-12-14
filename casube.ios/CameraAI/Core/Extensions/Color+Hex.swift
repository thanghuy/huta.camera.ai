import SwiftUI
import UIKit

extension Color {
    /// Color from a 0xRRGGBB literal. Only `DesignSystem/Tokens/Palette.swift` may call this.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension Color {
    /// A color that switches when the user turns on Increase Contrast
    /// (Settings › Accessibility › Display & Text Size). Resolved by UIKit per trait
    /// collection, so views never need to read the contrast setting themselves.
    /// Only the `DesignSystem/Tokens` files may call this.
    init(_ base: Color, highContrast: Color) {
        let base = UIColor(base)
        let highContrast = UIColor(highContrast)
        self.init(uiColor: UIColor { traits in
            traits.accessibilityContrast == .high ? highContrast : base
        })
    }
}
