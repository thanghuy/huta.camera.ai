import SwiftUI

/// LEGACY (v1) — design v2 uses no gradients except the shutter ring (`shutterRing`).
/// Everything else here is removed in GĐ 8.
/// Named gradients. Stops reference `Palette`; alphas here are part of the
/// gradient's definition (the one place literal opacities are allowed besides `Opacity`).
enum Gradients {
    /// Onboarding hero: linear-gradient(160deg, #FFC72C, #F0AE00)
    static let hero = LinearGradient(
        colors: [Palette.yellow500, Palette.yellow600],
        startPoint: UnitPoint(x: 0.33, y: 0),
        endPoint: UnitPoint(x: 0.67, y: 1)
    )

    /// Dark CTA: linear-gradient(135deg, #2A2A24, #0E0E0C)
    static let cta = LinearGradient(
        colors: [Palette.charcoal800, Palette.charcoal950],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Translucent dark pill behind badges, hints and toasts.
    static let pill = LinearGradient(
        colors: [Palette.charcoal700.opacity(0.72), Palette.charcoal970.opacity(0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Frosted light-on-dark button fill.
    static let glass = LinearGradient(
        colors: [Palette.white.opacity(0.22), Palette.white.opacity(0.06)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Pose card thumbnail: linear-gradient(155deg, #FFF3D0, #FFDA7A, #F0AE00)
    static let cardThumb = LinearGradient(
        stops: [
            .init(color: Palette.yellow100, location: 0),
            .init(color: Palette.yellow400, location: 0.55),
            .init(color: Palette.yellow600, location: 1),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Bottom shade laid over the pose card thumbnail.
    static let cardThumbShade = LinearGradient(
        stops: [
            .init(color: .clear, location: 0.55),
            .init(color: AppColor.Overlay.cardShade, location: 1),
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Idle pose card background.
    static let cardIdle = LinearGradient(
        colors: [Palette.sand50, Palette.sand150],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Selected pose card background.
    static let cardSelected = LinearGradient(
        colors: [Palette.yellow50, Palette.yellow200],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Photo-library thumb button.
    static let photoButton = LinearGradient(
        stops: [
            .init(color: Palette.sand700, location: 0),
            .init(color: Palette.charcoal750, location: 0.6),
            .init(color: Palette.charcoal910, location: 1),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Horizontal glow of the viewfinder scanline.
    static let scanline = LinearGradient(
        colors: [.clear, Palette.yellow500, .clear],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Conic shutter ring for a match color pair (color → light → color).
    static func shutterRing(color: Color, light: Color) -> AngularGradient {
        AngularGradient(colors: [color, light, color], center: .center, angle: .degrees(180))
    }
}
