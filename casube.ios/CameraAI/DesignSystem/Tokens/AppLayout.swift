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
        /// Group-suggestion toast: above the zoom pill at the bottom of the preview.
        static let toastBottom = Sizes.touchTarget + Spacing.s12
        /// Toast text inset from its leading edge (the trailing × carries its own margin).
        static let toastLeading = Spacing.s16
        /// Gap between the toast's text, button and ×.
        static let toastGap = Spacing.s4
    }

    /// "Chưa thấy ai trong khung" bottom sheet over the camera.
    enum LostSheet {
        /// Grabber from the top edge.
        static let top = Spacing.s10
        /// Bottom padding above the home indicator.
        static let bottom = Spacing.s12
        /// Gap between grabber, header, tips and buttons.
        static let gap = Spacing.s16
        /// Badge ↔ title block; title ↔ subtitle.
        static let headerGap = Spacing.s12
        static let titleGap = Spacing.s2
        /// Between tips, and number ↔ tip text.
        static let tipGap = Spacing.s10
    }

    /// Camera held sideways (design 20, 844×390): tool column · preview · mode list ·
    /// shutter column, between the safe-area insets.
    enum CameraLandscape {
        /// Flash / timer / "…" / AUTO column.
        static let toolColumn: CGFloat = 56
        /// Vertical list of shot modes.
        static let modeColumn: CGFloat = 128
        /// Flip · shutter · gallery column.
        static let shutterColumn: CGFloat = 104
        /// Gap between the tools; between mode rows.
        static let toolGap = Spacing.s2
        static let modeRowGap = Spacing.s2
        /// Mode list side padding; mode row inner padding; thumbnail ↔ label.
        static let modeColumnPadding = Spacing.s4
        static let modeRowHorizontal = Spacing.s6
        static let modeLabelGap = Spacing.s8
        /// Between flip, shutter and gallery (design 26).
        static let shutterGap = Spacing.s28
        /// Preview box margin inside its area.
        static let viewfinderPadding = Spacing.s4
        /// Smallest margin at the screen ends when the safe area gives none.
        static let minimumInset = Spacing.s20
        /// "…" menu from the top of the screen.
        static let menuTop = Spacing.s12
        /// The "mất người" sheet stays as wide as the 16:9 preview box.
        static let sheetMaxWidth: CGFloat = 480
    }

    /// Countdown card in the middle of the preview.
    enum Countdown {
        /// Card padding: top and bottom / sides.
        static let cardVertical = Spacing.s16
        static let cardHorizontal = Spacing.s24
        /// Gap between the label, the ring and "HUỶ".
        static let gap = Spacing.s16
        /// "HUỶ" outline button label padding.
        static let cancelHorizontal = Spacing.s24
    }

    /// Review screen (photo just taken).
    enum Review {
        /// Header side padding (the 44pt buttons carry their own margin).
        static let headerHorizontal = Spacing.s8
        /// Match pill / saved pill from the photo's edges.
        static let photoInset = Spacing.s16
        /// Button pair block: top padding, gap between the buttons and the note.
        static let actionsTop = Spacing.s20
        static let actionsGap = Spacing.s12
        /// The accent button is this many times as wide as the outline one (design flex 1 : 1.4).
        static let accentWidthRatio: CGFloat = 1.4
    }

    /// Center alert dialog (save errors).
    enum Dialog {
        /// Distance from the screen edges.
        static let screenHorizontal = Spacing.s28
        /// Card padding: top / sides / bottom.
        static let top = Spacing.s24
        static let horizontal = Spacing.s20
        static let bottom = Spacing.s16
        /// Gap between badge, title, body and buttons.
        static let gap = Spacing.s10
        /// Extra space under the body, above the buttons.
        static let bodyBottom = Spacing.s8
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
