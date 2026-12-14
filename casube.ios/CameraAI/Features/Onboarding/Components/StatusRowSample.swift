import SwiftUI

/// Onboarding page 3: one sample match state — the state icon in a ring, then
/// "Còn xa · 35% · Tiến lại gần máy".
struct StatusRowSample: View {
    let state: MatchState
    var percent: Int?
    var direction: MoveDirection?

    var body: some View {
        HStack(spacing: Spacing.s8) {
            Image(systemName: state.icon(direction: direction))
                .iconStyle(.pill)
                .foregroundStyle(state.color)
                .frame(width: Sizes.chip, height: Sizes.chip)
                .overlay(Circle().strokeBorder(state.color, lineWidth: Sizes.Stroke.selected))
                .accessibilityHidden(true)
            MatchStatusLine(
                state: state,
                percent: percent,
                hint: state.hint(direction: direction, autoCapture: true).text
            )
            Spacer(minLength: 0)
        }
        .padding(.vertical, Spacing.s10)
        .padding(.horizontal, Spacing.s16)
        .background(AppColor.Control.row, in: RoundedRectangle(cornerRadius: Radius.row, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
