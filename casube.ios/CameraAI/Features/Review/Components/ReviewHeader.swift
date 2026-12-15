import SwiftUI

/// × (back to the camera) · "Ảnh vừa chụp" + "TOÀN THÂN · 4:3" · share. Once the photo is saved
/// the "CHIA SẺ" button below takes over, so the header share goes away.
struct ReviewHeader: View {
    let photo: CapturedPhoto
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            IconCircleButton(systemName: Icon.close, label: L10n.Review.A11y.close, action: onClose)

            Spacer(minLength: 0)
            VStack(spacing: 0) {
                Text(L10n.Review.title)
                    .textStyle(.buttonL)
                    .foregroundStyle(AppColor.Text.primary)
                    .accessibilityAddTraits(.isHeader)
                Text(L10n.Review.subtitle(mode: photo.mode.label, ratio: photo.ratio.rawValue))
                    .textStyle(.eyebrow)
                    .foregroundStyle(AppColor.Text.secondary)
            }
            .lineLimit(1)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)

            if photo.isSaved {
                Color.clear.frame(width: Sizes.touchTarget, height: Sizes.touchTarget)
            } else {
                PhotoShareLink(photo: photo) {
                    IconCircle(systemName: Icon.share)
                        .frame(width: Sizes.touchTarget, height: Sizes.touchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(L10n.Review.A11y.share))
                .transition(.opacity)
            }
        }
        .frame(height: Sizes.reviewHeader)
        .padding(.horizontal, AppLayout.Review.headerHorizontal)
    }
}
