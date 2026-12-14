import SwiftUI

/// The 4-value match state — the single source that drives EVERY match-colored
/// visual (viewfinder border, corner brackets, badge, arrows, hint, shutter ring).
/// Config values are ported verbatim from the mockup's MATCH_CONFIG.
enum MatchState: String, CaseIterable, Identifiable {
    case none, far, close, perfect

    var id: String { rawValue }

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

    var config: Config {
        switch self {
        case .none:
            Config(color: AppColor.Match.none, light: AppColor.Match.noneLight, percent: 0,
                   label: L10n.Match.notDetected, hint: L10n.Match.Hint.none.text,
                   arrows: .edges, dashedBorder: true)
        case .far:
            Config(color: AppColor.Match.far, light: AppColor.Match.farLight, percent: 35,
                   label: L10n.Match.percent(35), hint: L10n.Match.Hint.far.text,
                   arrows: .edges, dashedBorder: false)
        case .close:
            Config(color: AppColor.Match.close, light: AppColor.Match.closeLight, percent: 78,
                   label: L10n.Match.percent(78), hint: L10n.Match.Hint.close.text,
                   arrows: .side, dashedBorder: false)
        case .perfect:
            Config(color: AppColor.Match.perfect, light: AppColor.Match.perfectLight, percent: 97,
                   label: L10n.Match.percent(97), hint: L10n.Match.Hint.perfect.text,
                   arrows: .none, dashedBorder: false)
        }
    }

    /// Vietnamese label for the DEBUG dev switch (not translated).
    var devLabel: String {
        switch self {
        case .none: L10n.Match.Dev.none
        case .far: L10n.Match.Dev.far
        case .close: L10n.Match.Dev.close
        case .perfect: L10n.Match.Dev.perfect
        }
    }
}
