import SwiftUI

/// Outline capsule — the secondary action beside a primary one ("CHỤP LẠI", "CHỤP THỦ CÔNG").
struct SecondaryButtonStyle: ButtonStyle {
    var scale: ButtonScale = .large

    func makeBody(configuration: Configuration) -> some View {
        CapsuleButtonBody(
            configuration: configuration,
            scale: scale,
            colors: CapsuleButtonColors(
                fill: configuration.isPressed ? AppColor.Control.fill : .clear,
                foreground: AppColor.Text.primary,
                stroke: AppColor.Border.strong
            )
        )
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
    static func secondary(_ scale: ButtonScale) -> SecondaryButtonStyle { SecondaryButtonStyle(scale: scale) }
}
