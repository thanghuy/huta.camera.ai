import SwiftUI

/// Top-center pill in the viewfinder: colored dot + "% khớp" label.
/// Shows the matcher's real `percent` when one is given and someone is detected;
/// otherwise the state's canned label (e.g. "Không nhận diện").
struct MatchBadge: View {
    var state: MatchState
    /// Real 0…100 match percent from `PoseMatchResult`; nil → `state.config.label`.
    var percent: Int? = nil

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(state.config.color)
                .frame(width: 6, height: 6)
            Text(label)
                .font(AppFont.medium(11))
                .monospacedDigit()
                .foregroundStyle(.white)
                .contentTransition(.numericText(value: Double(shownPercent ?? 0)))
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 12)
        .background(Tokens.pillGradient, in: RoundedRectangle(cornerRadius: 12))
        .animation(.snappy(duration: 0.3), value: shownPercent)
    }

    private var shownPercent: Int? {
        guard state != .none, let percent else { return nil }
        return min(max(percent, 0), 100)
    }

    private var label: String {
        if let shownPercent { return "\(shownPercent)% khớp" }
        return state.config.label
    }
}

#Preview("Huy hiệu") {
    VStack(spacing: 10) {
        MatchBadge(state: .none)
        MatchBadge(state: .far, percent: 41)
        MatchBadge(state: .close, percent: 82)
        MatchBadge(state: .perfect)
    }
    .padding()
    .background(Tokens.cameraBackground)
}
