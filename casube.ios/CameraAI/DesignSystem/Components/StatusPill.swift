import SwiftUI

/// The match status pill floating at the top of the viewfinder (and in the onboarding
/// demo): state icon · label · percent · hint on a translucent capsule.
struct StatusPill: View {
    let state: MatchState
    var percent: Int?
    var direction: MoveDirection?
    let hint: LocalizedStringKey

    var body: some View {
        HStack(spacing: Spacing.s6) {
            Image(systemName: state.icon(direction: direction))
                .iconStyle(.pill)
                .foregroundStyle(state.color)
                .accessibilityHidden(true)
            MatchStatusLine(state: state, percent: percent, hint: hint)
        }
        .padding(.vertical, Spacing.s6)
        .padding(.horizontal, Spacing.s12)
        .background(AppColor.Surface.overlay, in: RoundedRectangle(cornerRadius: Radius.statusPill, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.s12) {
        StatusPill(state: .none, hint: L10n.Match.Hint.none.text)
        StatusPill(state: .far, percent: 35, direction: .closer, hint: L10n.Match.Hint.far.text)
        StatusPill(state: .close, percent: 78, direction: .left, hint: L10n.Match.Hint.close.text)
        StatusPill(state: .perfect, percent: 96, hint: L10n.Match.Hint.perfect.text)
        StatusPill(state: .lowlight, hint: L10n.Match.Hint.lowlight.text)
    }
    .padding(AppLayout.Screen.gutter)
    .background(AppColor.Surface.viewfinder)
}
#endif
