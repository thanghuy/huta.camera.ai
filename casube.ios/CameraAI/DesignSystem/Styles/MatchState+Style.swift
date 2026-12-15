import SwiftUI

/// The fixed look of one match state: one value per state, all fields side by side.
struct MatchStateStyle {
    /// Guide frame, status-pill icon, arrows.
    let color: Color
    /// Highlight in the shutter ring's conic sweep.
    let lightColor: Color
    /// Status-pill label ("Gần rồi").
    let label: LocalizedStringKey
    /// Whether the status pill shows the match percent.
    let showsPercent: Bool
    /// Status-pill icon; nil when it depends on the direction (`close` shows an arrow).
    let icon: String?
    /// Guide frame outline width.
    let frameLineWidth: CGFloat
    /// Dashed outline while nobody is detected.
    let isFrameDashed: Bool
    /// Green glow ring around the matched frame.
    let hasFrameGlow: Bool
}

/// Everything a view needs to draw a match state. The ONLY place that maps a
/// `MatchState` to colors, icons and copy — views never pick these themselves.
extension MatchState {
    /// The one place that says how each state looks. The `switch` is exhaustive, so a new
    /// state does not compile until it has its row.
    var style: MatchStateStyle {
        switch self {
        case .none:
            MatchStateStyle(
                color: AppColor.Match.none, lightColor: AppColor.Match.noneLight, label: L10n.Match.Label.none,
                showsPercent: false, icon: Icon.matchNone,
                frameLineWidth: Sizes.Stroke.regular, isFrameDashed: true, hasFrameGlow: false
            )
        case .far:
            MatchStateStyle(
                color: AppColor.Match.far, lightColor: AppColor.Match.farLight, label: L10n.Match.Label.far,
                showsPercent: true, icon: Icon.matchFar,
                frameLineWidth: Sizes.Stroke.regular, isFrameDashed: false, hasFrameGlow: false
            )
        case .close:
            MatchStateStyle(
                color: AppColor.Match.close, lightColor: AppColor.Match.closeLight, label: L10n.Match.Label.close,
                showsPercent: true, icon: nil,
                frameLineWidth: Sizes.Stroke.regular, isFrameDashed: false, hasFrameGlow: false
            )
        case .perfect:
            MatchStateStyle(
                color: AppColor.Match.perfect, lightColor: AppColor.Match.perfectLight, label: L10n.Match.Label.perfect,
                showsPercent: true, icon: Icon.matchPerfect,
                frameLineWidth: Sizes.Stroke.matched, isFrameDashed: false, hasFrameGlow: true
            )
        case .lowlight:
            MatchStateStyle(
                color: AppColor.Warning.lowlight, lightColor: AppColor.Warning.lowlightLight, label: L10n.Match.Label.lowlight,
                showsPercent: false, icon: Icon.lowLight,
                frameLineWidth: Sizes.Stroke.regular, isFrameDashed: false, hasFrameGlow: false
            )
        }
    }

    var color: Color { style.color }
    var lightColor: Color { style.lightColor }
    var label: LocalizedStringKey { style.label }
    var showsPercent: Bool { style.showsPercent }
    var frameLineWidth: CGFloat { style.frameLineWidth }
    var isFrameDashed: Bool { style.isFrameDashed }
    var hasFrameGlow: Bool { style.hasFrameGlow }

    /// Status-pill label color: the state color, except white while nobody is seen.
    var labelColor: Color {
        self == .none ? AppColor.Text.primary : color
    }

    /// Status-pill icon. `direction` picks the arrow for `close`.
    func icon(direction: MoveDirection?) -> String {
        style.icon ?? Self.icon(for: direction ?? .closer)
    }

    /// What to do next — shown in the pill and spoken by voice guidance.
    /// The direction wins for far/close, so a far-but-off-centre subject is told to move,
    /// not to come closer.
    func hint(direction: MoveDirection?, autoCapture: Bool) -> SpokenText {
        switch self {
        case .none: return L10n.Match.Hint.none
        case .lowlight: return L10n.Match.Hint.lowlight
        case .perfect: return autoCapture ? L10n.Match.Hint.perfect : L10n.Match.Hint.perfectManual
        case .far, .close:
            switch direction {
            case .back: return L10n.Match.Hint.stepBack
            case .up, .down, .left, .right: return L10n.Match.Hint.close
            case .closer, nil: return L10n.Match.Hint.far
            }
        }
    }

    /// Arrows around the guide frame.
    func arrows(direction: MoveDirection?) -> GuideArrows {
        switch self {
        case .none, .perfect, .lowlight: return .none
        case .far, .close:
            guard let direction else { return .none }
            switch direction {
            case .closer: return .inward
            case .back: return .none
            case .up, .down, .left, .right: return .single(direction)
            }
        }
    }

    private static func icon(for direction: MoveDirection) -> String {
        switch direction {
        case .up: Icon.arrowUp
        case .down: Icon.arrowDown
        case .left: Icon.arrowLeft
        case .right: Icon.arrowRight
        case .closer: Icon.moveCloser
        case .back: Icon.moveBack
        }
    }
}

#if DEBUG
extension MatchState {
    /// Label for the DEBUG-only match-state switch (not translated).
    var devLabel: String {
        switch self {
        case .none: L10n.Match.Dev.none
        case .far: L10n.Match.Dev.far
        case .close: L10n.Match.Dev.close
        case .perfect: L10n.Match.Dev.perfect
        case .lowlight: L10n.Match.Dev.lowlight
        }
    }

    /// Sample result shown while the dev switch / `--match-state` forces this state
    /// (the design's example numbers).
    var devSample: MatchResult {
        switch self {
        case .none: MatchResult(state: .none, percent: 0, direction: nil, personCount: 0)
        case .far: MatchResult(state: .far, percent: 35, direction: .closer, personCount: 1)
        case .close: MatchResult(state: .close, percent: 78, direction: .right, personCount: 1)
        case .perfect: MatchResult(state: .perfect, percent: 97, direction: nil, personCount: 1)
        case .lowlight: MatchResult(state: .lowlight, percent: 0, direction: nil, personCount: 1)
        }
    }
}
#endif
