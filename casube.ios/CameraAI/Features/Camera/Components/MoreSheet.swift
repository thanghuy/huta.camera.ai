import SwiftUI

/// The "…" options sideways: a bottom sheet drawn inside the turned landscape layout
/// (a system menu or sheet would come up portrait). Same items as `MoreMenu`: grid and
/// voice toggles, then the language sheet and the onboarding replay, which close it.
struct MoreSheet: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            SheetHeader(title: L10n.Camera.Menu.title) { store.isMoreSheetOpen = false }

            VStack(spacing: 0) {
                Toggle(isOn: $store.preferences.grid) {
                    rowLabel(L10n.Camera.Menu.grid, systemName: Icon.grid)
                }
                .modifier(Row())
                divider
                Toggle(isOn: $store.preferences.voice) {
                    rowLabel(L10n.Camera.Menu.voice, systemName: Icon.voice)
                }
                .modifier(Row())
                divider
                Button {
                    store.isMoreSheetOpen = false
                    store.isSettingsOpen = true
                } label: {
                    rowLabel(L10n.Camera.Menu.language, systemName: Icon.language)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .modifier(Row())
                divider
                Button {
                    store.isMoreSheetOpen = false
                    store.isGuideReplayOpen = true
                } label: {
                    rowLabel(L10n.Camera.Menu.replayGuide, systemName: Icon.replayGuide)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .modifier(Row())
            }
            .tint(AppColor.Accent.base)
            .background(AppColor.Control.row, in: RoundedRectangle(cornerRadius: Radius.row, style: .continuous))
            .padding(.horizontal, AppLayout.Settings.groupHorizontal)
            .padding(.top, AppLayout.Settings.sectionTop)
            .padding(.bottom, AppLayout.CameraLandscape.sheetBottom)
        }
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Radius.sheet, topTrailingRadius: Radius.sheet, style: .continuous)
                .fill(AppColor.Surface.raised)
                .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { store.isMoreSheetOpen = false }
    }

    private func rowLabel(_ title: LocalizedStringKey, systemName: String) -> some View {
        Label {
            Text(title)
                .textStyle(.control)
        } icon: {
            Image(systemName: systemName)
                .iconStyle(.button)
        }
        .foregroundStyle(AppColor.Text.primary)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColor.Border.subtle)
            .frame(height: Sizes.Stroke.hairline)
            .padding(.leading, AppLayout.Settings.rowHorizontal)
            .accessibilityHidden(true)
    }

    /// Row padding and the 44pt minimum height.
    private struct Row: ViewModifier {
        func body(content: Content) -> some View {
            content
                .padding(.horizontal, AppLayout.Settings.rowHorizontal)
                .padding(.vertical, AppLayout.Settings.rowVertical)
                .frame(minHeight: Sizes.menuItem)
        }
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
}
#endif
