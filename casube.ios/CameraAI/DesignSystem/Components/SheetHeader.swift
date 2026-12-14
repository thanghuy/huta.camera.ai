import SwiftUI

/// Shared bottom-sheet header: grabber + title + round close button.
struct SheetHeader: View {
    var title: LocalizedStringKey
    var onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(AppColor.Border.strong)
                .frame(width: Sizes.Grabber.width, height: Sizes.Grabber.height)
                .padding(.top, Spacing.s10)
                .padding(.bottom, Spacing.s4)

            HStack {
                Text(title)
                    .textStyle(.titleS)
                    .foregroundStyle(AppColor.Text.primary)
                Spacer()
                IconCircleButton(systemName: Icon.close, label: L10n.Common.close, action: onClose)
            }
            .padding(.horizontal, AppLayout.Sheet.horizontal)
            .padding(.top, Spacing.s4)
        }
    }
}
