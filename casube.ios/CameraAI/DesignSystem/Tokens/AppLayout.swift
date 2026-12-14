import CoreGraphics

/// Screen-level placement constants (insets, offsets, detents). Values on the
/// spacing scale reference `Spacing`; one-off positions are kept exact.
/// (Named `AppLayout` to avoid clashing with SwiftUI's `Layout` protocol.)
enum AppLayout {
    /// Screen-level margins of the v2 design.
    enum Screen {
        /// Horizontal gutter for buttons and navigation rows.
        static let gutter = Spacing.s20
        /// Horizontal margin of onboarding text blocks.
        static let text = Spacing.s28
        /// Horizontal margin of the shutter row and permission screens.
        static let wide = Spacing.s32
        /// Horizontal padding inside bottom sheets.
        static let sheet = Spacing.s24
        /// Gap between eyebrow, headline and paragraph.
        static let headingGap = Spacing.s10
        /// Gap between two buttons side by side.
        static let buttonPairGap = Spacing.s10
    }

    // MARK: - LEGACY (v1) – xoá ở GĐ 8

    enum Onboarding {
        static let contentTop = Spacing.huge
        static let contentHorizontal = Spacing.huge
        static let contentBottom = Spacing.lg
        static let contentSpacing = Spacing.lg
        static let ctaTop = Spacing.xxl
        /// Language button in the hero's top-trailing corner.
        static let languageButtonTrailing = Spacing.lg
    }

    enum Camera {
        static let topBarHorizontal = Spacing.xxxl
        static let topBarTop = Spacing.sm
        static let viewfinderPadding = Spacing.lg
        static let controlsHorizontal = Spacing.xxl
        static let actionRowHorizontal = Spacing.huge
        /// Aspect-ratio popup position below the top-bar button.
        static let aspectMenuTop: CGFloat = 40
        static let aspectMenuTrailing = topBarHorizontal
        /// "Đã lưu" toast distance from the bottom edge (sits above the shutter).
        static let toastBottom: CGFloat = 220
    }

    enum Viewfinder {
        /// Edge arrows: distance from top/bottom edge.
        static let arrowVerticalInset: CGFloat = 54
        /// Edge + side arrows: distance from left/right edge.
        static let arrowHorizontalInset = Spacing.xxxl
        /// Badge (top) and hint (bottom) inset.
        static let chromeInset = Spacing.xl
    }

    enum Sheet {
        /// Height as a fraction of the screen.
        static let detent: CGFloat = 0.78
        static let horizontal = Spacing.xxl
        static let bottom = Spacing.xxxl
        static let gridSpacing = Spacing.md
        static let cardGridSpacing = Spacing.lg
    }
    enum Settings {
        /// Section caption above the grouped rows.
        static let sectionTop = Spacing.xl
        static let sectionBottom = Spacing.md
        /// Inset of the grouped rows from the sheet edge.
        static let groupHorizontal = Spacing.xl
        static let rowHorizontal = Spacing.xl
        static let rowVertical = Spacing.md
        static let noteTop = Spacing.lg
    }
}
