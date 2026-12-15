// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
import Foundation

/// In-app language choice. `.system` follows the device / iOS per-app language
/// setting; the others force a language regardless of the device.
///
/// The choice is applied two ways:
/// - immediately, by injecting `locale` into the SwiftUI environment at the root
///   (every `Text` with a localized key re-resolves against it);
/// - on next launch, by writing `AppleLanguages` so the bundle, Info.plist
///   permission prompts and system UI also use it.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, vi, en

    /// What one concrete language needs: the catalog code, its name in its own language,
    /// and the speech voice. One row per language — a new language is a case above, a row
    /// here and its translations in `Localizable.xcstrings`.
    struct Info: Equatable {
        let code: String
        /// Always written in the language itself (never translated), so a user can find
        /// theirs from any UI language.
        let nativeName: String
        /// BCP 47 tag of the speech voice.
        let speechVoice: String
    }

    private static let infos: [AppLanguage: Info] = [
        .vi: Info(code: "vi", nativeName: "Tiếng Việt", speechVoice: "vi-VN"),
        .en: Info(code: "en", nativeName: "English", speechVoice: "en-US"),
    ]

    /// Every language but "follow the system", in picker order.
    static let concrete: [AppLanguage] = allCases.filter { $0 != .system }

    /// The source language: used when the device prefers none of ours.
    static let fallback: AppLanguage = .vi

    static let storageKey = "cameraai.language"

    var id: String { rawValue }

    /// This language's row; `.system` gets the row of the language it resolves to.
    var info: Info { Self.infos[resolved] ?? Self.infos[Self.fallback]! }

    /// Name shown in the picker. Empty for `.system`, which the picker labels itself.
    var nativeName: String { self == .system ? "" : info.nativeName }

    /// The locale injected into the SwiftUI environment.
    var locale: Locale { Locale(identifier: info.code) }

    /// The choice saved by the language sheet (read where `@AppStorage` isn't available).
    static func saved(defaults: UserDefaults = .standard) -> AppLanguage {
        defaults.string(forKey: storageKey).flatMap(AppLanguage.init(rawValue:)) ?? .system
    }

    /// `.system` replaced by the language it currently resolves to.
    var resolved: AppLanguage {
        self == .system ? Self.systemResolved() : self
    }

    /// Catalog language code used to look up spoken strings ("vi", "en").
    var languageCode: String { info.code }

    /// BCP 47 tag of the speech voice.
    var speechVoice: String { info.speechVoice }

    /// Persists the bundle-level override so launch-time strings (permission
    /// prompts, system UI) follow the choice after the app restarts.
    func applyToBundle(defaults: UserDefaults = .standard) {
        if self == .system {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([info.code], forKey: "AppleLanguages")
        }
    }

    /// The app language the system picks when following the device.
    /// Read live from `AppleLanguages` (not `Bundle.main.preferredLocalizations`,
    /// which is fixed at launch), so switching back to `.system` takes effect
    /// without a restart.
    static func systemResolved(defaults: UserDefaults = .standard) -> AppLanguage {
        let preferred = defaults.stringArray(forKey: "AppleLanguages") ?? Locale.preferredLanguages
        // First preferred language whose language subtag ("en" of "en-US", "pt_BR") is one of ours.
        let code = preferred.lazy
            .compactMap { $0.split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map { String($0).lowercased() } }
            .first { tag in concrete.contains { infos[$0]?.code == tag } }
        return concrete.first { infos[$0]?.code == code } ?? fallback
    }
}
