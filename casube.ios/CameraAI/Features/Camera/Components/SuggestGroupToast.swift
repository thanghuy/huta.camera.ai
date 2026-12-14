import SwiftUI

/// Toast over the preview when three or more people stay in a single-person mode:
/// "Thấy N người trong khung" · "CHUYỂN SANG NHÓM" · ×.
struct SuggestGroupToast: View {
    let personCount: Int
    let onAccept: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: AppLayout.Camera.toastGap) {
            Text(L10n.Camera.SuggestGroup.peopleInFrame(personCount))
                .textStyle(.control)
                .foregroundStyle(AppColor.Text.primary)
                .lineLimit(1)
                .minimumScaleFactor(ButtonScale.minimumTextScale)

            Button(L10n.Camera.SuggestGroup.switchToGroup, action: onAccept)
                .buttonStyle(.primary(.small))
                .fixedSize()

            Button(action: onDismiss) {
                Image(systemName: Icon.close)
                    .iconStyle(.pill)
                    .foregroundStyle(AppColor.Text.primary)
                    .frame(width: Sizes.touchTarget, height: Sizes.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(L10n.Camera.SuggestGroup.dismiss))
        }
        .padding(.leading, AppLayout.Camera.toastLeading)
        .frame(minHeight: Sizes.touchTarget)
        .background(AppColor.Surface.overlayStrong, in: Capsule())
        .overlay {
            Capsule().strokeBorder(AppColor.Accent.ring, lineWidth: Sizes.Stroke.hairline)
        }
        .elevation(.toast)
        .accessibilityElement(children: .contain)
    }
}

#if DEBUG
#Preview {
    SuggestGroupToast(personCount: 3, onAccept: {}, onDismiss: {})
        .padding(AppLayout.Screen.gutter)
        .background(AppColor.Surface.viewfinder)
}
#endif
