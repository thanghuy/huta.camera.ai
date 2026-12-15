import XCTest
@testable import CameraAI

/// The "…" options list shared by `MoreMenu` and `MoreSheet` (iOS only: it reads the app's UI types).
@MainActor
final class MoreOptionTests: XCTestCase {
    func testTogglesAndActionsSplitEveryOptionOnce() {
        XCTAssertEqual(MoreOption.toggles + MoreOption.actions, MoreOption.allCases)
        XCTAssertEqual(MoreOption.toggles, [.grid, .voice])
        XCTAssertEqual(MoreOption.actions, [.language, .replayGuide])
    }

    func testEveryOptionHasAnIcon() {
        for option in MoreOption.allCases {
            XCTAssertFalse(option.icon.isEmpty, "\(option)")
        }
    }

    func testToggleKeyPathsTouchTheirPreference() {
        var preferences = CameraPreferences()
        for option in MoreOption.toggles {
            guard case .toggle(let keyPath) = option.kind else { return XCTFail("\(option)") }
            let before = preferences[keyPath: keyPath]
            preferences[keyPath: keyPath] = !before
            XCTAssertNotEqual(preferences[keyPath: keyPath], before, "\(option)")
        }
    }

    func testActionsOpenTheirScreenAndCloseTheSheet() {
        let store = CameraStore()
        store.isMoreSheetOpen = true
        MoreOption.language.perform(on: store)
        XCTAssertTrue(store.isSettingsOpen)
        XCTAssertFalse(store.isMoreSheetOpen)

        store.isSettingsOpen = false
        MoreOption.replayGuide.perform(on: store)
        XCTAssertTrue(store.isGuideReplayOpen)
    }
}
