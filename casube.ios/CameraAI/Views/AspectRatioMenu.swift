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

struct AspectRatioMenu: View {
    @Binding var aspectRatio: AspectRatio
    @Binding var isMenuOpen: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            ForEach(AspectRatio.allCases) { ratio in
                let isSelected = aspectRatio == ratio
                Button {
                    aspectRatio = ratio
                    withAnimation(Motion.menu) { isMenuOpen = false }
                } label: {
                    Text(ratio.rawValue)
                        .textStyle(.callout)
                        .foregroundStyle(isSelected ? AppColor.Foreground.onPrimary : AppColor.Foreground.onDark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, Spacing.md)
                        .padding(.horizontal, Spacing.xl)
                        .background(
                            isSelected ? AppColor.Surface.selected : Color.clear,
                            in: RoundedRectangle(cornerRadius: Radius.control)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Spacing.sm)
        .frame(minWidth: Sizes.aspectMenuMinWidth)
        .background(AppColor.Surface.menu, in: RoundedRectangle(cornerRadius: Radius.menu))
        .elevation(.menu)
    }
}
