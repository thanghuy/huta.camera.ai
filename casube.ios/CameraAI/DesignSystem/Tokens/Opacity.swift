import CoreGraphics

/// Named opacity levels applied to whole views with `.opacity(...)`.
/// Translucent COLORS (fills, scrims, text tints) are defined in `AppColor`.
enum Opacity {
    /// Unselected items in the shot-mode strip.
    static let unselectedMode: Double = 0.55
    /// Disabled buttons (e.g. the gallery button before the first photo).
    static let disabled: Double = 0.4
}
