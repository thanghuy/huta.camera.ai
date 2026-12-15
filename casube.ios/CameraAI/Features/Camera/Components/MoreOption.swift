import SwiftUI

/// One entry of the "…" options. The list lives here once: `MoreMenu` (system menu upright)
/// and `MoreSheet` (sheet sideways) both loop over `allCases`, so they cannot drift apart.
enum MoreOption: CaseIterable, Identifiable {
    case grid, voice, language, replayGuide

    enum Kind {
        /// A switch on one of the camera preferences.
        case toggle(WritableKeyPath<CameraPreferences, Bool>)
        /// Opens another screen.
        case action
    }

    var id: Self { self }

    var label: LocalizedStringKey {
        switch self {
        case .grid: L10n.Camera.Menu.grid
        case .voice: L10n.Camera.Menu.voice
        case .language: L10n.Camera.Menu.language
        case .replayGuide: L10n.Camera.Menu.replayGuide
        }
    }

    var icon: String {
        switch self {
        case .grid: Icon.grid
        case .voice: Icon.voice
        case .language: Icon.language
        case .replayGuide: Icon.replayGuide
        }
    }

    var kind: Kind {
        switch self {
        case .grid: .toggle(\.grid)
        case .voice: .toggle(\.voice)
        case .language, .replayGuide: .action
        }
    }

    /// The switches, shown first.
    static var toggles: [MoreOption] { allCases.filter { if case .toggle = $0.kind { true } else { false } } }
    /// The entries that open a screen, shown after the switches.
    static var actions: [MoreOption] { allCases.filter { if case .action = $0.kind { true } else { false } } }

    /// What an action entry does. The sheet closes first (a no-op for the menu, which the
    /// system closes itself).
    @MainActor
    func perform(on store: CameraStore) {
        store.isMoreSheetOpen = false
        switch self {
        case .language: store.isSettingsOpen = true
        case .replayGuide: store.isGuideReplayOpen = true
        case .grid, .voice: break
        }
    }
}
