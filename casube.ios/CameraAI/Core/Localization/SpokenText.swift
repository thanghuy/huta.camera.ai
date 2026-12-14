import SwiftUI

/// A user-facing string that is both SHOWN and SPOKEN (voice guidance).
///
/// `LocalizedStringKey` can't be turned back into a `String`, and SwiftUI resolves it
/// against the environment locale, which speech can't see. So strings the voice reads
/// keep their raw catalog key: views show `text`, `VoiceGuide` speaks
/// `resolved(languageCode:)`. Their catalog entries are marked `"extractionState": "manual"`
/// because the compiler can't extract a key held in a variable.
struct SpokenText: Hashable {
    /// Catalog key = the Vietnamese source text.
    let key: String

    var text: LocalizedStringKey { LocalizedStringKey(key) }

    /// The string in a specific app language ("vi", "en"), independent of the device language.
    func resolved(languageCode: String) -> String {
        L10n.resolve(key, languageCode: languageCode)
    }
}
