import SwiftUI

/// Horizontal category filter chips (Tất cả + the 4 categories).
struct CategoryChips: View {
    @Binding var selected: PoseCategory?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.md) {
                chip(label: L10n.PoseLibrary.allCategories, isSelected: selected == nil) { selected = nil }
                ForEach(PoseCategory.allCases) { category in
                    chip(label: category.label, isSelected: selected == category) {
                        selected = category
                    }
                }
            }
            .padding(.horizontal, AppLayout.Sheet.horizontal)
            .padding(.vertical, Spacing.lg)
        }
    }

    private func chip(label: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .textStyle(.callout)
                .foregroundStyle(isSelected ? AppColor.Foreground.onInk : AppColor.Foreground.primary)
                .padding(.vertical, Spacing.md)
                .padding(.horizontal, Spacing.xl)
                .background(
                    isSelected ? AppColor.Surface.chipSelected : AppColor.Surface.chip,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}
