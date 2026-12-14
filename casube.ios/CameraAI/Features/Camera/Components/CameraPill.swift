import SwiftUI

/// The 30pt capsule of the top bar's right side ("AUTO", "4:3 ⌄"), centered in a 44pt
/// hit area. `isOn` fills it with the accent (AUTO on); otherwise it sits on the
/// control fill with `foreground` text.
struct CameraPill<Label: View>: View {
    var isOn = false
    var foreground: Color = AppColor.Text.primary
    let action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.s6) { label }
                .textStyle(.control)
                .foregroundStyle(isOn ? AppColor.Accent.on : foreground)
                .padding(.horizontal, AppLayout.Camera.pillHorizontal)
                .frame(height: Sizes.chip)
                .background(isOn ? AppColor.Accent.base : AppColor.Control.fill, in: Capsule())
                .padding(.horizontal, AppLayout.Camera.pillHitMargin)
                .frame(minHeight: Sizes.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
