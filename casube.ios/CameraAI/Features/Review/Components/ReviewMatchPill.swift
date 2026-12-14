import SwiftUI

/// "✓ Chuẩn khung · 97%" on the photo — only for shots taken while framed (D11).
struct ReviewMatchPill: View {
    let percent: Int

    var body: some View {
        HStack(spacing: Spacing.s6) {
            Image(systemName: MatchState.perfect.icon(direction: nil))
                .iconStyle(.pill)
                .accessibilityHidden(true)
            Text(L10n.Review.framed)
            Text(verbatim: L10n.dotSeparator)
                .foregroundStyle(AppColor.Text.tertiary)
                .accessibilityHidden(true)
            Text(L10n.Match.percent(percent))
                .monospacedDigit()
                .foregroundStyle(AppColor.Text.secondary)
        }
        .foregroundStyle(MatchState.perfect.labelColor)
        .textStyle(.status)
        .lineLimit(1)
        .padding(.vertical, Spacing.s6)
        .padding(.horizontal, Spacing.s12)
        .background(AppColor.Surface.overlay, in: RoundedRectangle(cornerRadius: Radius.statusPill, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
