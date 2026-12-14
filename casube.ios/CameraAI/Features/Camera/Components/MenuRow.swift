import SwiftUI

/// A row of the "…" menu: icon · label · checkmark when `isChecked` is set and true.
/// `isChecked == nil` = a plain action row (no checkmark column).
struct MenuRow: View {
    let systemName: String
    let title: LocalizedStringKey
    var isChecked: Bool?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.s10) {
                Image(systemName: systemName)
                    .iconStyle(.button)
                    .accessibilityHidden(true)
                Text(title)
                    .textStyle(.control)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let isChecked {
                    Image(systemName: Icon.checkmark)
                        .iconStyle(.menuCheck)
                        .foregroundStyle(AppColor.Accent.base)
                        .opacity(isChecked ? 1 : 0)
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(AppColor.Text.primary)
            .padding(.horizontal, Spacing.s16)
            .frame(minHeight: Sizes.menuItem)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChecked == true ? .isSelected : [])
    }
}
