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

    static let storageKey = "cameraai.language"

    var id: String { rawValue }

    /// Name shown in the picker. Language names are always written in their own
    /// language (not translated), so a user can find theirs from any UI language.
    var nativeName: String {
        switch self {
        case .system: ""
        case .vi: L10n.Settings.vietnamese
        case .en: L10n.Settings.english
        }
    }

    /// The locale injected into the SwiftUI environment.
    var locale: Locale {
        switch self {
        case .system: Locale(identifier: Self.systemResolved().rawValue)
        case .vi, .en: Locale(identifier: rawValue)
        }
    }

    /// The choice saved by the language sheet (read where `@AppStorage` isn't available).
    static func saved(defaults: UserDefaults = .standard) -> AppLanguage {
        defaults.string(forKey: storageKey).flatMap(AppLanguage.init(rawValue:)) ?? .system
    }

    /// `.system` replaced by the language it currently resolves to.
    var resolved: AppLanguage {
        self == .system ? Self.systemResolved() : self
    }

    /// Catalog language code used to look up spoken strings ("vi", "en").
    var languageCode: String { resolved.rawValue }

    /// BCP 47 tag of the speech voice.
    var speechVoice: String {
        resolved == .en ? "en-US" : "vi-VN"
    }

    /// Persists the bundle-level override so launch-time strings (permission
    /// prompts, system UI) follow the choice after the app restarts.
    func applyToBundle(defaults: UserDefaults = .standard) {
        switch self {
        case .system: defaults.removeObject(forKey: "AppleLanguages")
        case .vi, .en: defaults.set([rawValue], forKey: "AppleLanguages")
        }
    }

    /// The app language the system picks when following the device.
    /// Read live from `AppleLanguages` (not `Bundle.main.preferredLocalizations`,
    /// which is fixed at launch), so switching back to `.system` takes effect
    /// without a restart.
    static func systemResolved(defaults: UserDefaults = .standard) -> AppLanguage {
        let preferred = defaults.stringArray(forKey: "AppleLanguages") ?? Locale.preferredLanguages
        let code = Bundle.preferredLocalizations(from: ["vi", "en"], forPreferences: preferred).first ?? "vi"
        return code.hasPrefix("en") ? .en : .vi
    }
}
