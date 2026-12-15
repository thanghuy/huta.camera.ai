import CoreGraphics

/// Named opacity levels applied to whole views with `.opacity(...)`.
/// Translucent COLORS (fills, scrims, text tints) are defined in `AppColor`.
enum Opacity {
    /// Disabled buttons (e.g. the gallery button before the first photo).
    static let disabled: Double = 0.4
}
