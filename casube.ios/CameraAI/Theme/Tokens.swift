import SwiftUI

/// TRANSITIONAL ALIASES — do not use in new code.
///
/// The design system now lives in `Palette` / `AppColor` / `Gradients` (and the other
/// files in `Theme/`). These names only keep not-yet-migrated views compiling during
/// phase C; each one forwards to the new token so there is a single source of truth.
/// Delete this file once `grep -rn "Tokens\." --include=*.swift .` returns nothing.
enum Tokens {
    // MARK: Core palette
    static let yellow = AppColor.Brand.primary
    static let ink = AppColor.Brand.ink
    static let cream = Palette.sand100
    static let muted = AppColor.Foreground.secondary
    static let deepYellow = AppColor.Brand.primaryDeep

    // MARK: Camera screen surfaces
    static let cameraBackground = AppColor.Surface.camera
    static let viewfinderInner = AppColor.Surface.viewfinder
    static let menuBackground = AppColor.Surface.menu
    static let chipIdle = AppColor.Surface.chip
    static let hairline = AppColor.Border.hairline

    // MARK: Match-state palette
    static let matchNone = AppColor.Match.none
    static let matchNoneLight = AppColor.Match.noneLight
    static let matchFar = AppColor.Match.far
    static let matchFarLight = AppColor.Match.farLight
    static let matchClose = AppColor.Match.close
    static let matchCloseLight = AppColor.Match.closeLight
    static let matchPerfect = AppColor.Match.perfect
    static let matchPerfectLight = AppColor.Match.perfectLight

    // MARK: Gradients
    static let heroGradient = Gradients.hero
    static let ctaGradient = Gradients.cta
    static let pillGradient = Gradients.pill
    static let cardThumbGradient = Gradients.cardThumb
    static let cardIdleGradient = Gradients.cardIdle
    static let cardSelectedGradient = Gradients.cardSelected
    static let photoButtonGradient = Gradients.photoButton
    static let glassGradient = Gradients.glass
}
