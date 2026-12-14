import CoreGraphics

/// Named opacity levels applied to whole views with `.opacity(...)`.
/// Translucent COLORS (fills, scrims, text tints) are defined in `AppColor`.
enum Opacity {
    /// Unselected items in the shot-mode strip.
    static let unselectedMode: Double = 0.55
    /// Disabled buttons (e.g. the gallery button before the first photo).
    static let disabled: Double = 0.4

    // MARK: - LEGACY (v1) – xoá ở GĐ 8
    static let gridLine: Double = 0.04
    static let controlFill: Double = 0.14
    static let cardShade: Double = 0.16
    static let matchedGuide: Double = 0.18
    static let dimmed: Double = 0.35
    static let scanline: Double = 0.5
    static let thumbIcon: Double = 0.85
    static let heroFigure: Double = 0.95
}
