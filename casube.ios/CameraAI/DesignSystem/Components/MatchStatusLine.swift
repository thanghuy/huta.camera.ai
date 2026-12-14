import SwiftUI

/// "Gần rồi · 78% · Dịch theo mũi tên" — state label in the state color, the percent
/// (when the state shows one and it is given), and the hint. SF 14, one line.
/// Used inside `StatusPill` and the onboarding status samples.
struct MatchStatusLine: View {
    let state: MatchState
    var percent: Int?
    let hint: LocalizedStringKey

    var body: some View {
        HStack(spacing: Spacing.s6) {
            Text(state.label)
                .foregroundStyle(state.labelColor)
            if let percent, state.showsPercent {
                separator
                Text(L10n.Match.percent(percent))
                    .monospacedDigit()
                    .foregroundStyle(AppColor.Text.secondary)
            }
            separator
            Text(hint)
                .foregroundStyle(AppColor.Text.primary)
        }
        .textStyle(.status)
        .lineLimit(1)
    }

    private var separator: some View {
        Text(verbatim: L10n.dotSeparator)
            .foregroundStyle(AppColor.Text.tertiary)
            .accessibilityHidden(true)
    }
}
