import SwiftUI

/// "✓ Đã lưu vào Ảnh" at the top of the photo once it is saved.
struct SavedPill: View {
    var body: some View {
        HStack(spacing: Spacing.s8) {
            Image(systemName: Icon.checkmark)
                .iconStyle(.status)
                .foregroundStyle(AppColor.Success.base)
                .accessibilityHidden(true)
            Text(L10n.Review.saved)
                .textStyle(.nav)
                .foregroundStyle(AppColor.Text.primary)
        }
        .padding(.horizontal, Spacing.s16)
        .frame(minHeight: Sizes.touchTarget)
        .background(AppColor.Surface.overlayStrong, in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}
