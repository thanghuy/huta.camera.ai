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

    // MARK: Table-driven

    func testEveryConcreteLanguageHasACompleteRow() {
        XCTAssertEqual(AppLanguage.concrete, [.vi, .en])
        for language in AppLanguage.concrete {
            XCTAssertFalse(language.info.code.isEmpty, "\(language)")
            XCTAssertFalse(language.nativeName.isEmpty, "\(language)")
            XCTAssertTrue(language.speechVoice.contains("-"), "\(language) is a BCP 47 tag")
            XCTAssertEqual(language.languageCode, language.info.code)
        }
    }

    func testCodesAndNamesAreUnique() {
        let rows = AppLanguage.concrete.map(\.info)
        XCTAssertEqual(Set(rows.map(\.code)).count, rows.count)
        XCTAssertEqual(Set(rows.map(\.nativeName)).count, rows.count)
    }

    func testEachLanguageIsWrittenInItself() {
        XCTAssertEqual(AppLanguage.vi.nativeName, "Tiếng Việt")
        XCTAssertEqual(AppLanguage.en.nativeName, "English")
        XCTAssertEqual(AppLanguage.system.nativeName, "")
    }

    func testSpeechVoiceFollowsTheLanguage() {
        XCTAssertEqual(AppLanguage.vi.speechVoice, "vi-VN")
        XCTAssertEqual(AppLanguage.en.speechVoice, "en-US")
    }

    func testEveryConcreteLanguageRoundTripsThroughTheBundleOverride() {
        for language in AppLanguage.concrete {
            language.applyToBundle(defaults: defaults)
            XCTAssertEqual(AppLanguage.systemResolved(defaults: defaults), language, "\(language)")
        }
    }

    func testSystemRemovesTheOverrideAndTakesTheDevicesRow() {
        AppLanguage.en.applyToBundle(defaults: defaults)
        AppLanguage.system.applyToBundle(defaults: defaults)
        // Look at the suite's own domain: `stringArray(forKey:)` would also see the
        // device's global AppleLanguages (e.g. "en-VN" on a simulator).
        XCTAssertNil(defaults.persistentDomain(forName: suite)?["AppleLanguages"])

        // `system.info` reads UserDefaults.standard, so resolve against the test suite.
        defaults.set(["en-GB"], forKey: "AppleLanguages")
        let resolved = AppLanguage.systemResolved(defaults: defaults)
        XCTAssertEqual(resolved, .en)
        XCTAssertEqual(resolved.info, AppLanguage.en.info)
        XCTAssertEqual(resolved.languageCode, "en")
    }

    func testUnsupportedDeviceLanguageFallsBackToTheSource() {
        defaults.set(["th-TH"], forKey: "AppleLanguages")
        XCTAssertEqual(AppLanguage.systemResolved(defaults: defaults), AppLanguage.fallback)
    }

    func testSavedChoiceDefaultsToSystem() {
        XCTAssertEqual(AppLanguage.saved(defaults: defaults), .system)
        defaults.set("en", forKey: AppLanguage.storageKey)
        XCTAssertEqual(AppLanguage.saved(defaults: defaults), .en)
    }
}
