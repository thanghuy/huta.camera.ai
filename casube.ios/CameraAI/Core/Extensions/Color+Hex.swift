import SwiftUI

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
