import CoreGraphics

/// The spacing scale — used for padding AND stack/grid spacing. Step names follow the
/// design tokens (`space-10` → `Spacing.s10`). Off-scale values snap to the nearest step;
/// when equidistant, take the larger step.
/// Screen-level roles (gutter, sheet padding…) live in `AppLayout`.
enum Spacing {
    /// Gap between zoom chips; preview padding.
    static let s2: CGFloat = 2
    /// Small padding; label ↔ thumbnail.
    static let s4: CGFloat = 4
    /// Icon ↔ text in pills; progress-dot gap; menu padding.
    static let s6: CGFloat = 6
    /// Gap between list rows; row padding; icon gap inside buttons.
    static let s8: CGFloat = 8
    /// Heading block gap; top-bar padding; gap between paired buttons.
    static let s10: CGFloat = 10
    /// Default gap between elements.
    static let s12: CGFloat = 12
    /// Gap between blocks in a bottom sheet.
    static let s16: CGFloat = 16
    /// Screen gutter for buttons and navigation.
    static let s20: CGFloat = 20
    /// Bottom-sheet horizontal padding; list margins.
    static let s24: CGFloat = 24
    /// Onboarding text margins; icon ↔ text on permission screens.
    static let s28: CGFloat = 28
    /// Shutter-row margins; permission screen margins.
    static let s32: CGFloat = 32
}
