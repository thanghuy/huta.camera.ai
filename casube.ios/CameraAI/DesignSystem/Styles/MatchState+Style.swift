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
}
#endif

// MARK: - LEGACY (v1 camera components) – xoá ở GĐ 8

extension MatchState {
    enum Arrows {
        case edges, side, none
    }

    struct Config {
        let color: Color
        let light: Color
        let percent: Int
        let label: LocalizedStringKey
        let hint: LocalizedStringKey
        let arrows: Arrows
        let dashedBorder: Bool
    }

    /// v1 fixed-percent config read by `Viewfinder`, `MatchBadge`, `DirectionArrows`, `ShutterButton`.
    var config: Config {
        switch self {
        case .none:
            Config(color: color, light: lightColor, percent: 0, label: label,
                   hint: L10n.Match.Hint.none.text, arrows: .edges, dashedBorder: true)
        case .far:
            Config(color: color, light: lightColor, percent: 35, label: L10n.Match.percent(35),
                   hint: L10n.Match.Hint.far.text, arrows: .edges, dashedBorder: false)
        case .close:
            Config(color: color, light: lightColor, percent: 78, label: L10n.Match.percent(78),
                   hint: L10n.Match.Hint.close.text, arrows: .side, dashedBorder: false)
        case .perfect:
            Config(color: color, light: lightColor, percent: 97, label: L10n.Match.percent(97),
                   hint: L10n.Match.Hint.perfect.text, arrows: .none, dashedBorder: false)
        case .lowlight:
            Config(color: color, light: lightColor, percent: 0, label: label,
                   hint: L10n.Match.Hint.lowlight.text, arrows: .none, dashedBorder: false)
        }
    }
}
