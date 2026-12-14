import SwiftUI

/// Small "Đã lưu" confirmation shown after a photo is saved to the library.
struct SavedToast: View {
    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: Icon.checkmark)
                .iconStyle(.control)
                .foregroundStyle(AppColor.Foreground.accent)
            Text(L10n.Camera.saved)
                .textStyle(.callout)
                .foregroundStyle(AppColor.Foreground.onDark)
        }
        .padding(.vertical, Spacing.md)
        .padding(.horizontal, Spacing.xl)
        .background(Gradients.pill, in: Capsule())
        .transition(Motion.toastTransition)
    }
}
