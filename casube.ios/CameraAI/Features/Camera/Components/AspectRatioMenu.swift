import SwiftUI

/// Popup listing 4:3 / 16:9 / 1:1 below the aspect-ratio button.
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
