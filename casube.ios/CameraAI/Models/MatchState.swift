// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
// Colors, icons, labels and hints: `MatchState+Style` (DesignSystem/Styles).

/// How well the subject fits the guide frame — the single source for every
/// match-driven visual (guide frame, status pill, arrows, shutter ring) and for
/// voice guidance. Views read `store.displayMatchState`, never the raw AI result.
enum MatchState: String, CaseIterable, Identifiable {
    /// Nobody (or not enough of the body / not enough people) in the preview.
    case none
    /// Detected but far from fitting (< 50%).
    case far
    /// Nearly fits (50–89%).
    case close
    /// Fits (≥ 90%) — auto capture may start.
    case perfect
    /// Too dark to guide reliably. Display-only: set by the light meter, never by the matcher.
    case lowlight

    var id: String { rawValue }

    /// The state to display given the light meter (decision D5): when it is too dark,
    /// `lowlight` replaces none / far / close, but never hides a match.
    func shown(isLowLight: Bool) -> MatchState {
        guard isLowLight, self != .perfect else { return self }
        return .lowlight
    }
}
