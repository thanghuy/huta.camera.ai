import SwiftUI

/// The "…" menu: grid and voice toggles; language sheet and the onboarding replay.
struct MoreMenu: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        MenuCard {
            MenuRow(systemName: Icon.grid, title: L10n.Camera.Menu.grid, isChecked: store.preferences.grid) {
                store.preferences.grid.toggle()
            }
            MenuRow(systemName: Icon.voice, title: L10n.Camera.Menu.voice, isChecked: store.preferences.voice) {
                store.preferences.voice.toggle()
            }
            Rectangle()
                .fill(AppColor.Border.subtle)
                .frame(height: Sizes.Stroke.hairline)
                .padding(.vertical, Spacing.s4)
                .padding(.horizontal, Spacing.s8)
                .accessibilityHidden(true)
            MenuRow(systemName: Icon.language, title: L10n.Camera.Menu.language) {
                close()
                store.isSettingsOpen = true
            }
            MenuRow(systemName: Icon.replayGuide, title: L10n.Camera.Menu.replayGuide) {
                close()
                store.isGuideReplayOpen = true
            }
        }
        .frame(width: Sizes.Menu.moreWidth)
    }

    private func close() {
        withAnimation(Motion.fade) { store.openMenu = nil }
    }
}
