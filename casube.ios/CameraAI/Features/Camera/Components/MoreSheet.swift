import SwiftUI

/// The "…" options sideways: a bottom sheet drawn inside the turned landscape layout
/// (a system menu or sheet would come up portrait). Same items as `MoreMenu`: grid and
/// voice toggles, then the language sheet and the onboarding replay, which close it.
/// The content is a standard `NavigationStack` + `Form`.
struct MoreSheet: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
                Toggle(isOn: $store.preferences.grid) {
                    Label(L10n.Camera.Menu.grid, systemImage: Icon.grid)
                }
                Toggle(isOn: $store.preferences.voice) {
                    Label(L10n.Camera.Menu.voice, systemImage: Icon.voice)
                }
                Button {
                    store.isMoreSheetOpen = false
                    store.isSettingsOpen = true
                } label: {
                    Label(L10n.Camera.Menu.language, systemImage: Icon.language)
                }
                Button {
                    store.isMoreSheetOpen = false
                    store.isGuideReplayOpen = true
                } label: {
                    Label(L10n.Camera.Menu.replayGuide, systemImage: Icon.replayGuide)
                }
            }
            .navigationTitle(L10n.Camera.Menu.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { store.isMoreSheetOpen = false } label: {
                        Label(L10n.Common.close, systemImage: Icon.close)
                    }
                }
            }
        }
        .tint(AppColor.Accent.base)
        .frame(height: AppLayout.CameraLandscape.sheetHeight)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: Radius.sheet, topTrailingRadius: Radius.sheet, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { store.isMoreSheetOpen = false }
    }
}

#if DEBUG
#Preview {
    ZStack(alignment: .bottom) {
        AppColor.Overlay.scrim.ignoresSafeArea()
        MoreSheet()
            .frame(maxWidth: AppLayout.CameraLandscape.sheetMaxWidth)
    }
    .background(AppColor.Surface.base)
    .environment(CameraStore())
    .preferredColorScheme(.dark)
}
#endif
