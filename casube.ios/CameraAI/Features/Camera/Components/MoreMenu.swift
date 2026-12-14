import SwiftUI

/// The "…" button upright: a system pull-down `Menu` with the grid and voice toggles,
/// then the language sheet and the onboarding replay. The toggles keep the menu open;
/// the two actions close it. Sideways the button opens `MoreSheet` instead (the app is
/// portrait-locked, so a system menu would come up turned 90°).
struct MoreMenu: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Menu {
            Section {
                Toggle(isOn: $store.preferences.grid) {
                    Label(L10n.Camera.Menu.grid, systemImage: Icon.grid)
                }
                Toggle(isOn: $store.preferences.voice) {
                    Label(L10n.Camera.Menu.voice, systemImage: Icon.voice)
                }
            }
            .menuActionDismissBehavior(.disabled)
            Section {
                Button(L10n.Camera.Menu.language, systemImage: Icon.language) {
                    store.isSettingsOpen = true
                }
                Button(L10n.Camera.Menu.replayGuide, systemImage: Icon.replayGuide) {
                    store.isGuideReplayOpen = true
                }
            }
        } label: {
            IconCircle(systemName: Icon.more, isGlass: true)
                .frame(width: Sizes.touchTarget, height: Sizes.touchTarget)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuOrder(.fixed)
        .accessibilityLabel(Text(L10n.Camera.A11y.more))
    }
}
