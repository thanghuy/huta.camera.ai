import CoreGraphics

/// Named opacity levels. Used by `AppColor.Overlay` (translucent colors) and by
/// `.opacity(...)` on views. Gradient stop alphas live in `Gradients`.
enum Opacity {
    /// Viewfinder 40pt background grid lines.
    static let gridLine: Double = 0.04
    /// Translucent white fill behind small top-bar controls.
    static let controlFill: Double = 0.14
    /// Bottom shade over the pose-card thumbnail.
    static let cardShade: Double = 0.16
    /// Silhouette guide once the pose is matched (fades out of the way).
    static let matchedGuide: Double = 0.18
    /// Rule-of-thirds lines; also the low point of pulse animations.
    static let dimmed: Double = 0.35
    /// Drop shadow under floating menus.
    static let shadow: Double = 0.4
    /// Scanline sweep.
    static let scanline: Double = 0.5
    /// Icon drawn over a photo thumbnail.
    static let thumbIcon: Double = 0.85
    /// Onboarding hero silhouette.
    static let heroFigure: Double = 0.95
}
