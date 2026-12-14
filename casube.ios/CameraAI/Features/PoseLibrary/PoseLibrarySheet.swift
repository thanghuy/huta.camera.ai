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
