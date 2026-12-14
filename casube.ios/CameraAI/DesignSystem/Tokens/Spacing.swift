import CoreGraphics

/// The spacing scale — used for padding AND stack/grid spacing.
/// Off-scale mockup values snap to the nearest step; when equidistant, take the
/// larger step (5 → 6, 7 → 8, 9 → 8, 10 → 12, 11 → 12, 14 → 16, 18 → 20, 22 → 24, 28 → 32).
enum Spacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let sm: CGFloat = 6
    static let md: CGFloat = 8
    static let lg: CGFloat = 12
    static let xl: CGFloat = 16
    static let xxl: CGFloat = 20
    static let xxxl: CGFloat = 24
    static let huge: CGFloat = 32
}
