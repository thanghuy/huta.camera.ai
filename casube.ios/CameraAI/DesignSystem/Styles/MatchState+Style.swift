import SwiftUI

/// Everything a view needs to draw a match state. The ONLY place that maps a
/// `MatchState` to colors, icons and copy — views never pick these themselves.
extension MatchState {
    /// Guide frame, status-pill icon, arrows.
    var color: Color {
        switch self {
        case .none: AppColor.Match.none
        case .far: AppColor.Match.far
        case .close: AppColor.Match.close
        case .perfect: AppColor.Match.perfect
        case .lowlight: AppColor.Warning.lowlight
        }
    }

    /// Highlight in the shutter ring's conic sweep.
    var lightColor: Color {
        switch self {
        case .none: AppColor.Match.noneLight
        case .far: AppColor.Match.farLight
        case .close: AppColor.Match.closeLight
        case .perfect: AppColor.Match.perfectLight
        case .lowlight: AppColor.Warning.lowlightLight
        }
    }

    /// Status-pill label color: the state color, except white while nobody is seen.
    var labelColor: Color {
        self == .none ? AppColor.Text.primary : color
    }

    /// Status-pill label ("Gần rồi").
    var label: LocalizedStringKey {
        switch self {
        case .none: L10n.Match.Label.none
        case .far: L10n.Match.Label.far
        case .close: L10n.Match.Label.close
        case .perfect: L10n.Match.Label.perfect
        case .lowlight: L10n.Match.Label.lowlight
        }
    }

    /// Whether the status pill shows the match percent.
    var showsPercent: Bool {
        switch self {
        case .far, .close, .perfect: true
        case .none, .lowlight: false
        }
    }

    /// Status-pill icon. `direction` picks the arrow for `close`.
    func icon(direction: MoveDirection?) -> String {
        switch self {
        case .none: Icon.matchNone
        case .far: Icon.matchFar
        case .perfect: Icon.matchPerfect
        case .lowlight: Icon.lowLight
        case .close: Self.icon(for: direction ?? .closer)
        }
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

    /// Guide frame outline width.
    var frameLineWidth: CGFloat { self == .perfect ? Sizes.Stroke.matched : Sizes.Stroke.regular }
    /// Dashed outline while nobody is detected.
    var isFrameDashed: Bool { self == .none }
    /// Green glow ring around the matched frame.
    var hasFrameGlow: Bool { self == .perfect }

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
