#if DEBUG
import SwiftUI

/// DEBUG-only strip to force a match state and eyeball all four visual states.
/// "AI" returns control to the real pipeline (M4). Not compiled into Release.
struct MatchStateDevSwitch: View {
    @Binding var manualState: MatchState?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                chip(label: L10n.Match.Dev.ai, isSelected: manualState == nil) { manualState = nil }
                ForEach(MatchState.allCases) { state in
                    chip(label: state.devLabel, isSelected: manualState == state) {
                        manualState = state
                    }
                }
            }
            .padding(.horizontal, AppLayout.Camera.controlsHorizontal)
        }
    }

    private func chip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: label)
                .textStyle(.caption)
                .foregroundStyle(isSelected ? AppColor.Foreground.onInk : AppColor.Foreground.primary)
                .padding(.vertical, Spacing.md)
                .padding(.horizontal, Spacing.lg)
                .background(
                    isSelected ? AppColor.Surface.chipSelected : AppColor.Surface.chip,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}
#endif
