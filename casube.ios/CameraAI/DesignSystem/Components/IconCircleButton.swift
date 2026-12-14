import SwiftUI

/// A round icon button: a 34pt filled circle centered in a 44pt hit area, with an
/// optional badge on its bottom-right edge. Camera top bar (flash, timer, "…") and the
/// review header.
struct IconCircleButton<Badge: View>: View {
    let systemName: String
    let label: LocalizedStringKey
    var tint: Color = AppColor.Text.primary
    var fill: Color = AppColor.Control.fill
    var isGlass = false
    let action: () -> Void
    @ViewBuilder var badge: Badge

    var body: some View {
        Button(action: action) {
            IconCircle(systemName: systemName, tint: tint, fill: fill, isGlass: isGlass)
                .overlay(alignment: .bottomTrailing) {
                    badge.alignmentGuide(.trailing) { $0[.trailing] - Spacing.s4 }
                        .alignmentGuide(.bottom) { $0[.bottom] - Spacing.s4 }
                }
                .frame(width: Sizes.touchTarget, height: Sizes.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}

extension IconCircleButton where Badge == EmptyView {
    init(
        systemName: String,
        label: LocalizedStringKey,
        tint: Color = AppColor.Text.primary,
        fill: Color = AppColor.Control.fill,
        isGlass: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(systemName: systemName, label: label, tint: tint, fill: fill, isGlass: isGlass, action: action) {
            EmptyView()
        }
    }
}
