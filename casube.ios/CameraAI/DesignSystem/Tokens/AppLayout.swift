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

    /// Camera screen (portrait, design 390×844).
    enum Camera {
        /// Horizontal padding of the top bar.
        static let topBarHorizontal = Spacing.s10
        /// Viewfinder box margin: sides / top and bottom.
        static let viewfinderHorizontal = Spacing.s12
        static let viewfinderVertical = Spacing.s2
        /// Floating menus: distance from the screen edge.
        static let menuEdge = Spacing.s12
        /// Status pill below the top of the preview.
        static let statusPillTop = Spacing.s10
        /// Zoom pill from the preview's bottom-left corner.
        static let zoomInset = Spacing.s6
        /// Arrows inside the guide frame, from its edges.
        static let arrowInset = Spacing.s8
        /// Shot-mode strip padding (top / bottom) and side margin.
        static let modeStripTop = Spacing.s8
        static let modeStripBottom = Spacing.s4
        static let modeStripHorizontal = Spacing.s12
        /// Shot-mode items visible across the strip; the selected one sits in the middle.
        static let modeStripVisibleItems = 5
        /// Finger travel before a swipe on the strip changes the mode (design: 30).
        static let modeSwipeThreshold = Spacing.s32
        /// How many copies of the five modes the endless strip lays out.
        static let modeStripCopies = 7
        /// Shutter row padding (top / bottom); sides use `Screen.wide`.
        static let shutterRowTop = Spacing.s4
        static let shutterRowBottom = Spacing.s16
        /// AUTO / ratio pills: label padding, and the extra hit margin around each pill.
        static let pillHorizontal = Spacing.s10
        static let pillHitMargin = Spacing.s2
    }

    /// Bottom sheets (language sheet).
    enum Sheet {
        /// Height as a fraction of the screen.
        static let detent: CGFloat = 0.78
        static let horizontal = Screen.sheet
        static let bottom = Spacing.s24
    }

    /// Language sheet rows.
    enum Settings {
        /// Section caption above the grouped rows.
        static let sectionTop = Spacing.s16
        static let sectionBottom = Spacing.s8
        /// Inset of the grouped rows from the sheet edge.
        static let groupHorizontal = Spacing.s16
        static let rowHorizontal = Spacing.s16
        static let rowVertical = Spacing.s8
        static let noteTop = Spacing.s12
    }
}
