import SwiftUI

/// The look of a top-bar capsule ("AUTO", "4:3 ⌄"): a 30pt glass capsule centered in a
/// 44pt hit area. `isOn` fills it with the accent; otherwise it sits on the control fill with
/// `foreground` text. Wrapped by `CameraPill` (a button) and by the ratio `Menu`'s label.
struct CameraPillFace<Label: View>: View {
    var isOn = false
    var foreground: Color = AppColor.Text.primary
    @ViewBuilder var label: Label

    var body: some View {
        HStack(spacing: Spacing.s6) { label }
            .textStyle(.control)
            .foregroundStyle(isOn ? AppColor.Accent.on : foreground)
            .padding(.horizontal, AppLayout.Camera.pillHorizontal)
            .frame(height: Sizes.chip)
            .glassSurface(
                in: Capsule(),
                tint: isOn ? AppColor.Accent.base : nil,
                fallback: isOn ? AppColor.Accent.base : AppColor.Control.fill
            )
            .padding(.horizontal, AppLayout.Camera.pillHitMargin)
            .frame(minHeight: Sizes.touchTarget)
            .contentShape(Rectangle())
    }
}
