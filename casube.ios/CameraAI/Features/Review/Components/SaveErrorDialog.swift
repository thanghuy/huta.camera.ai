import SwiftUI

/// Center alert over the review screen when saving fails; the photo stays put.
/// Storage full → "THỬ LẠI" / "Để sau". No permission (D12, same look) → "MỞ CÀI ĐẶT" / "Để sau".
struct SaveErrorDialog: View {
    /// `.storageFull` or `.notAuthorized` (`.other` has no dialog).
    let failure: SaveFailure
    let onPrimary: () -> Void
    let onLater: () -> Void

    var body: some View {
        ZStack {
            AppColor.Overlay.scrim
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(spacing: AppLayout.Dialog.gap) {
                IconBadge(
                    systemName: Icon.saveError,
                    diameter: Sizes.dialogBadge,
                    iconStyle: .hero,
                    tint: AppColor.Danger.base,
                    fill: AppColor.Danger.badge
                )
                Text(title)
                    .textStyle(.title)
                    .foregroundStyle(AppColor.Text.primary)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .textStyle(.body)
                    .foregroundStyle(AppColor.Text.secondary)
                    .padding(.bottom, AppLayout.Dialog.bodyBottom)

                PrimaryButton(title: primaryTitle, scale: .medium, action: onPrimary)
                Button(L10n.SaveError.later, action: onLater)
                    .buttonStyle(.textLink)
                    .frame(maxWidth: .infinity)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, AppLayout.Dialog.top)
            .padding(.horizontal, AppLayout.Dialog.horizontal)
            .padding(.bottom, AppLayout.Dialog.bottom)
            .background(AppColor.Surface.raised, in: RoundedRectangle(cornerRadius: Radius.dialog, style: .continuous))
            .padding(.horizontal, AppLayout.Dialog.screenHorizontal)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, onLater)
        }
    }

    private var isStorage: Bool { failure == .storageFull }

    private var title: LocalizedStringKey { isStorage ? L10n.SaveError.storageTitle : L10n.SaveError.authTitle }
    private var message: LocalizedStringKey { isStorage ? L10n.SaveError.storageBody : L10n.SaveError.authBody }
    private var primaryTitle: LocalizedStringKey { isStorage ? L10n.SaveError.retry : L10n.SaveError.openSettings }
}

#if DEBUG
#Preview("Storage full") {
    SaveErrorDialog(failure: .storageFull, onPrimary: {}, onLater: {})
}

#Preview("Not authorized") {
    SaveErrorDialog(failure: .notAuthorized, onPrimary: {}, onLater: {})
}
#endif
