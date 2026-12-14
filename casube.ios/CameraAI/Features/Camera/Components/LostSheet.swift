import SwiftUI

/// Bottom sheet when nobody has been seen for 10 s: three numbered tips, then
/// "CHỤP THỦ CÔNG" (turns AUTO off) or "THỬ LẠI" (looks for another 10 s).
/// It also hides by itself as soon as someone steps into view.
struct LostSheet: View {
    let onManual: () -> Void
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppLayout.LostSheet.gap) {
            Capsule()
                .fill(AppColor.Border.strong)
                .frame(width: Sizes.Grabber.width, height: Sizes.Grabber.height)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            header
            tips

            HStack(spacing: AppLayout.Screen.buttonPairGap) {
                Button(L10n.Camera.Lost.manual, action: onManual)
                    .buttonStyle(.secondary(.medium))
                Button(L10n.Camera.Lost.retry, action: onRetry)
                    .buttonStyle(.primary(.medium))
            }
        }
        .padding(.top, AppLayout.LostSheet.top)
        .padding(.horizontal, AppLayout.Screen.sheet)
        .padding(.bottom, AppLayout.LostSheet.bottom)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Radius.sheet, topTrailingRadius: Radius.sheet, style: .continuous)
                .fill(AppColor.Surface.raised)
                .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onRetry)
    }

    private var header: some View {
        HStack(spacing: AppLayout.LostSheet.headerGap) {
            IconBadge(systemName: Icon.personMissing, diameter: Sizes.sheetBadge, iconStyle: .sheetBadge)
            VStack(alignment: .leading, spacing: AppLayout.LostSheet.titleGap) {
                Text(L10n.Camera.Lost.title)
                    .textStyle(.titleS)
                    .foregroundStyle(AppColor.Text.primary)
                    .accessibilityAddTraits(.isHeader)
                Text(L10n.Camera.Lost.body)
                    .textStyle(.bodyS)
                    .foregroundStyle(AppColor.Text.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var tips: some View {
        VStack(alignment: .leading, spacing: AppLayout.LostSheet.tipGap) {
            tip(1, L10n.Camera.Lost.tipDistance)
            tip(2, L10n.Camera.Lost.tipLight)
            tip(3, L10n.Camera.Lost.tipMode)
        }
        .textStyle(.body)
    }

    private func tip(_ number: Int, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: AppLayout.LostSheet.tipGap) {
            Text(verbatim: "\(number)")
                .monospacedDigit()
                .foregroundStyle(AppColor.Accent.base)
            Text(text)
                .foregroundStyle(AppColor.Text.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    ZStack(alignment: .bottom) {
        AppColor.Overlay.scrim.ignoresSafeArea()
        LostSheet(onManual: {}, onRetry: {})
    }
    .background(AppColor.Surface.base)
}
#endif
