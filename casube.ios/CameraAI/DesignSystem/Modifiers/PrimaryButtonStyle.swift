import SwiftUI

/// Accent capsule — the primary action ("TIẾP TỤC", "LƯU ẢNH", "CHUYỂN SANG NHÓM").
/// Fills the available width; size it with the container.
struct PrimaryButtonStyle: ButtonStyle {
    var scale: ButtonScale = .large

    func makeBody(configuration: Configuration) -> some View {
        CapsuleButtonBody(
            configuration: configuration,
            scale: scale,
            colors: CapsuleButtonColors(
                fill: configuration.isPressed ? AppColor.Accent.pressed : AppColor.Accent.base,
                foreground: AppColor.Accent.on
            )
        )
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
    static func primary(_ scale: ButtonScale) -> PrimaryButtonStyle { PrimaryButtonStyle(scale: scale) }
}
