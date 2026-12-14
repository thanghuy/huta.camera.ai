import SwiftUI

/// Shared bottom-sheet header: grabber + title + round close button.
struct SheetHeader: View {
    var title: String
    var onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(AppColor.Border.hairline)
                .frame(width: Sizes.Grabber.width, height: Sizes.Grabber.height)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.xs)

            HStack {
                Text(title)
                    .textStyle(.title)
                    .foregroundStyle(AppColor.Foreground.primary)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: Icon.close)
                        .iconStyle(.control)
                        .foregroundStyle(AppColor.Foreground.primary)
                        .frame(width: Sizes.closeButton, height: Sizes.closeButton)
                        .background(AppColor.Surface.chip, in: Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, AppLayout.Sheet.horizontal)
            .padding(.top, Spacing.lg)
            .padding(.bottom, Spacing.xs)
        }
    }
}

extension View {
    /// Shared bottom-sheet chrome: light surface, detent, corner radius.
    func sheetChrome() -> some View {
        padding(.bottom, AppLayout.Sheet.bottom)
            .background(AppColor.Surface.light)
            .presentationDetents([.fraction(AppLayout.Sheet.detent)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(Radius.sheet)
    }
}
