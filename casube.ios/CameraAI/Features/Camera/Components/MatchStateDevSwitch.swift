#if DEBUG
import SwiftUI

/// DEBUG-only strip under the shutter row to force a match state on a device.
/// "AI" hands control back to the pipeline. Not compiled into Release.
struct MatchStateDevSwitch: View {
    @Binding var manualState: MatchState?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.s6) {
                chip(L10n.Match.Dev.ai, isSelected: manualState == nil) { manualState = nil }
                ForEach(MatchState.allCases) { state in
                    chip(state.devLabel, isSelected: manualState == state) { manualState = state }
                }
            }
            .padding(.horizontal, AppLayout.Screen.gutter)
        }
    }

    private func chip(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: label)
                .textStyle(.badge)
                .foregroundStyle(isSelected ? AppColor.Accent.on : AppColor.Text.secondary)
                .padding(.horizontal, Spacing.s10)
                .frame(minHeight: Sizes.Button.small)
                .background(isSelected ? AppColor.Accent.base : AppColor.Control.fill, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
#endif
