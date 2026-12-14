import SwiftUI

/// 4:3 / 16:9 / 1:1 under the ratio pill; the selected row is filled with the accent.
/// Picking a ratio closes the menu; the preview box and guide frame animate to it.
struct AspectRatioMenu: View {
    @Environment(CameraStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        MenuCard {
            ForEach(AspectRatio.allCases) { ratio in
                row(ratio)
            }
        }
        .frame(minWidth: Sizes.Menu.ratioMinWidth)
        .fixedSize()
    }

    private func row(_ ratio: AspectRatio) -> some View {
        let isSelected = store.aspectRatio == ratio
        return Button {
            withAnimation(Motion.resolve(Motion.frame, reduceMotion: reduceMotion)) {
                store.aspectRatio = ratio
            }
            withAnimation(Motion.fade) { store.openMenu = nil }
        } label: {
            Text(verbatim: ratio.rawValue)
                .textStyle(.control)
                .foregroundStyle(isSelected ? AppColor.Accent.on : AppColor.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.s16)
                .frame(minHeight: Sizes.menuItem)
                .background(
                    isSelected ? AppColor.Accent.base : Color.clear,
                    in: RoundedRectangle(cornerRadius: Radius.menuItem, style: .continuous)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(L10n.Camera.A11y.aspectRatio(ratio.rawValue)))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
