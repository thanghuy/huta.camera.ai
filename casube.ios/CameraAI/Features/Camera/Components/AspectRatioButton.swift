import SwiftUI

/// Top-right aspect-ratio button (current ratio + chevron) and its popup menu.
/// Follows the camera-aspect-ratio-feature spec: 4:3 / 16:9 / 1:1, selected row
/// highlighted yellow, preview box animates to the chosen ratio.
struct AspectRatioButton: View {
    @Binding var aspectRatio: AspectRatio
    @Binding var isMenuOpen: Bool

    var body: some View {
        Button {
            withAnimation(Motion.menu) { isMenuOpen.toggle() }
        } label: {
            HStack(spacing: Spacing.xs) {
                Text(aspectRatio.rawValue)
                    .textStyle(.label)
                    .foregroundStyle(AppColor.Foreground.onDark)
                Image(systemName: Icon.chevronDown)
                    .iconStyle(.chevron)
                    .foregroundStyle(AppColor.Foreground.onDark)
                    .rotationEffect(.degrees(isMenuOpen ? 180 : 0))
            }
            .padding(.vertical, Spacing.sm)
            .padding(.horizontal, Spacing.md)
            .background(AppColor.Overlay.controlFill, in: RoundedRectangle(cornerRadius: Radius.control))
        }
        .buttonStyle(.plain)
    }
}
