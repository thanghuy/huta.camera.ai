import SwiftUI

/// Top-center pill in the viewfinder: colored dot + "% khớp" label.
struct MatchBadge: View {
    var state: MatchState

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Circle()
                .fill(state.config.color)
                .frame(width: Sizes.matchDot, height: Sizes.matchDot)
            Text(state.config.label)
                .textStyle(.caption)
                .foregroundStyle(AppColor.Foreground.onDark)
        }
        .padding(.vertical, Spacing.sm)
        .padding(.horizontal, Spacing.lg)
        .background(Gradients.pill, in: Capsule())
    }
}
