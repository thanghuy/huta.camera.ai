import CoreGraphics

/// Corner-radius scale + semantic radii.
/// Anything whose radius equals half its height (chips, pills, CTA, badge, toast,
/// grabber) uses `Capsule()` instead of a number.
/// Off-scale values snap: 10 → 12, 18 → 20.
enum Radius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24

    // MARK: Semantic
    /// Small controls on dark: aspect button, layer chip, menu rows.
    static let control = sm
    /// Square action buttons (photo library, flip camera).
    static let button = md
    /// Viewfinder frame.
    static let viewfinder = md
    /// Floating menus.
    static let menu = md
    /// Image thumbnails (pose card art, photo grid).
    static let thumbnail = md
    /// Grouped list (settings rows).
    static let group = lg
    /// Pose cards.
    static let card = xl
    /// Bottom sheets.
    static let sheet = xxl
}
