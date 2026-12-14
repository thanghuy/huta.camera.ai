#if DEBUG
import SwiftUI

/// DEBUG-only strip under the shutter row to force a match state on a device.
/// "AI" hands control back to the pipeline. Not compiled into Release.
struct MatchStateDevSwitch: View {
    @Binding var manualState: MatchState?

    var body: some View {
        ScrollView(.horizontal) {
            GlassGroup {
                HStack(spacing: Spacing.s6) {
                    chip(L10n.Match.Dev.ai, isSelected: manualState == nil) { manualState = nil }
                    ForEach(MatchState.allCases) { state in
                        chip(state.devLabel, isSelected: manualState == state) { manualState = state }
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .contentMargins(.horizontal, AppLayout.Screen.gutter, for: .scrollContent)
    }

    private func chip(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: label)
                .textStyle(.badge)
                .foregroundStyle(isSelected ? AppColor.Accent.on : AppColor.Text.primary)
        }
        .glassButtonStyle(isProminent: isSelected)
        .buttonBorderShape(.capsule)
        .tint(isSelected ? AppColor.Accent.base : nil)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
#endif
