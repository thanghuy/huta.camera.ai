import SwiftUI

/// "Thư viện ảnh" bottom sheet — MVP stub grid matching the mockup's colored
/// thumbnails. Wiring real recent photos via PhotoKit is optional later polish.
struct PhotoLibrarySheet: View {
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: AppLayout.Sheet.gridSpacing),
        count: 3
    )

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: L10n.PhotoLibrary.title) { dismiss() }

            ScrollView {
                LazyVGrid(columns: columns, spacing: AppLayout.Sheet.gridSpacing) {
                    ForEach(Array(AppColor.photoPlaceholders.enumerated()), id: \.offset) { _, color in
                        ZStack(alignment: .bottomTrailing) {
                            RoundedRectangle(cornerRadius: Radius.thumbnail)
                                .fill(color)
                                .aspectRatio(1, contentMode: .fit)
                            Image(systemName: Icon.photo)
                                .iconStyle(.inline)
                                .foregroundStyle(AppColor.Overlay.thumbIcon)
                                .padding(Spacing.sm)
                        }
                    }
                }
                .padding(.horizontal, AppLayout.Sheet.horizontal)
                .padding(.vertical, Spacing.lg)
            }
        }
        .sheetChrome()
    }
}
