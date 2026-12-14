import SwiftUI

/// "Thư viện dáng" bottom sheet: category chips + 2-column pose card grid.
struct PoseLibrarySheet: View {
    @Environment(CameraStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: AppLayout.Sheet.cardGridSpacing),
        GridItem(.flexible()),
    ]

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            SheetHeader(title: L10n.PoseLibrary.title) { dismiss() }

            CategoryChips(selected: $store.libraryCategory)

            ScrollView {
                LazyVGrid(columns: columns, spacing: AppLayout.Sheet.cardGridSpacing) {
                    ForEach(store.filteredPoses) { pose in
                        PoseCard(pose: pose, isSelected: store.selectedPoseID == pose.id) {
                            store.selectPose(pose)
                        }
                    }
                }
                .padding(.horizontal, AppLayout.Sheet.horizontal)
                .padding(.vertical, Spacing.sm)
            }
        }
        .sheetChrome()
    }
}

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

    private func chip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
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
