import CoreGraphics

/// Corner-radius scale (design tokens `radius-xs` … `radius-3xl`) + semantic radii.
/// Anything whose radius equals half its height (buttons, chips, pills, toasts, round
/// buttons) uses `Capsule()` / `Circle()` instead of a number (`radius-pill`).
enum Radius {
    static let xs: CGFloat = 2
    static let sm: CGFloat = 8
    static let md: CGFloat = 10
    static let lg: CGFloat = 12
    static let xl: CGFloat = 14
    static let xxl: CGFloat = 22
    static let xxxl: CGFloat = 24

    // MARK: Semantic
    /// Onboarding progress dots.
    static let progressDot = xs
    /// Aspect-ratio menu rows.
    static let menuItem = sm
    /// Guide frame on the preview; 52pt list thumbnails.
    static let guideFrame = md
    static let listThumbnail = md
    /// Camera preview box; floating menus.
    static let viewfinder = lg
    static let menu = lg
    /// List rows, 58pt shot-mode thumbnails, status pill.
    static let row = xl
    static let modeThumbnail = xl
    /// Landscape shot-mode list: thumbnail and selected row.
    static let landscapeThumbnail = sm
    static let landscapeModeRow = md
    static let statusPill = xl
    /// Center dialogs.
    static let dialog = xxl
    /// Bottom-sheet top corners; onboarding illustration card.
    static let sheet = xxxl
    static let card = xxxl

    // MARK: - LEGACY (v1 names) – xoá ở GĐ 8
    static let control = sm
    static let button = lg
    static let thumbnail = lg
    static let group = xl
}
