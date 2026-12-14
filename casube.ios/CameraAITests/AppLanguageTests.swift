import XCTest
@testable import CameraAI

/// In-app language setting: bundle override + system resolution.
final class AppLanguageTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "AppLanguageTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testForcedLanguageWritesAppleLanguages() {
        AppLanguage.en.applyToBundle(defaults: defaults)
        XCTAssertEqual(defaults.stringArray(forKey: "AppleLanguages"), ["en"])

        AppLanguage.vi.applyToBundle(defaults: defaults)
        XCTAssertEqual(defaults.stringArray(forKey: "AppleLanguages"), ["vi"])
    }

    func testSystemResolvesFromDevicePreferences() {
        defaults.set(["en-US", "vi-VN"], forKey: "AppleLanguages")
        XCTAssertEqual(AppLanguage.systemResolved(defaults: defaults), .en)

        defaults.set(["vi-VN", "en-US"], forKey: "AppleLanguages")
        XCTAssertEqual(AppLanguage.systemResolved(defaults: defaults), .vi)
    }

    func testForcedLocales() {
        XCTAssertEqual(AppLanguage.vi.locale.language.languageCode?.identifier, "vi")
        XCTAssertEqual(AppLanguage.en.locale.language.languageCode?.identifier, "en")
    }
}
