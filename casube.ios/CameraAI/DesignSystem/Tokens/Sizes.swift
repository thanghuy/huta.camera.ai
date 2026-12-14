import CoreGraphics

/// Fixed component dimensions — the sizes of things, kept exact from the design
/// (390×844 artboards; not rounded to the spacing scale). Silhouette path geometry
/// lives in `SilhouetteShape`, guide-frame geometry in `ShotMode`.
enum Sizes {
    /// Minimum hit area of every button (visible shapes may be smaller, centered inside).
    static let touchTarget: CGFloat = 44
    /// Round icon buttons in the camera top bar.
    static let iconButton: CGFloat = 34
    /// Visible face of chips and zoom buttons.
    static let chip: CGFloat = 30
    /// Round buttons beside the shutter (gallery, flip).
    static let sideButton: CGFloat = 50
    /// Camera top bar height.
    static let topBar: CGFloat = 48
    /// Minimum height of a menu row.
    static let menuItem: CGFloat = 44

    enum Button {
        /// Full-width primary buttons; review button pair.
        static let large: CGFloat = 56
        /// Buttons in bottom sheets and dialogs.
        static let medium: CGFloat = 50
        /// Button inside a toast.
        static let small: CGFloat = 36
    }

    enum Shutter {
        static let outer: CGFloat = 76
        /// White core, idle.
        static let inner: CGFloat = 58
        /// White core when matched (shows a checkmark).
        static let innerMatched: CGFloat = 50
        /// Rounded-square "stop" core during a countdown.
        static let innerStop: CGFloat = 30
        /// Thickness of the conic match ring (outer − idle core, halved).
        static let ring: CGFloat = 9
        /// Dark gap between the ring and the white core.
        static let coreGap: CGFloat = 3
    }

    enum Thumbnail {
        /// Shot-mode strip above the shutter.
        static let mode: CGFloat = 58
        /// Shot-mode list in onboarding.
        static let list: CGFloat = 52
        /// Shot-mode list of the landscape camera.
        static let landscape: CGFloat = 32
        /// Scale of unselected items in the shot-mode strip.
        static let unselectedScale: CGFloat = 0.88
    }

    enum ProgressDot {
        static let activeWidth: CGFloat = 22
        static let inactiveWidth: CGFloat = 8
        /// Height of every dot.
        static let size: CGFloat = 4
    }

    /// Onboarding page 1: animated mini viewfinder card.
    static let demoCard = CGSize(width: 236, height: 296)

    /// Countdown ring around the digits.
    static let countdownRing: CGFloat = 132
    /// Illustration circle on the permission screens.
    static let permissionBadge: CGFloat = 120
    /// Icon circle beside a bottom-sheet title ("Chưa thấy ai trong khung").
    static let sheetBadge: CGFloat = 44
    /// Illustration circle of the save-error dialog.
    static let dialogBadge: CGFloat = 64
    /// Review screen header (close · title · share).
    static let reviewHeader: CGFloat = 52

    enum Stroke {
        /// Hairline dividers and grid lines.
        static let hairline: CGFloat = 1
        /// Guide frame, selected-row inset ring, toast ring.
        static let regular: CGFloat = 1.5
        /// Selected shot-mode thumbnail ring.
        static let selected: CGFloat = 2
        /// Guide frame once matched.
        static let matched: CGFloat = 3
        /// Glow ring around the matched guide frame.
        static let glow: CGFloat = 4
        /// Countdown ring.
        static let countdown: CGFloat = 3
        /// Guide frame dash pattern (dash, gap) when nobody is detected.
        static let dash: [CGFloat] = [6, 4]
    }

    enum Viewfinder {
        /// How far the "move this way" arrow bobs.
        static let nudge: CGFloat = 5
    }

    /// Drag handle at the top of bottom sheets.
    enum Grabber {
        static let width: CGFloat = 36
        static let height: CGFloat = 5
    }

    /// Minimum width of a zoom chip's visible face (height: `chip`).
    static let chipMinWidth: CGFloat = 36

    /// Seconds badge on the timer button.
    enum Badge {
        static let height: CGFloat = 14
        static let minWidth: CGFloat = 16
    }

    enum Menu {
        /// Aspect-ratio menu.
        static let ratioMinWidth: CGFloat = 120
        /// "…" menu.
        static let moreWidth: CGFloat = 236
    }

    // MARK: - LEGACY (v1) – xoá ở GĐ 8
    static let actionButton: CGFloat = 44
    static let libraryButton: CGFloat = 38
    static let closeButton: CGFloat = 30
    static let ctaHeight: CGFloat = 54
    static let matchDot: CGFloat = 6
    static let aspectMenuMinWidth: CGFloat = 76
    static let poseCardThumbHeight: CGFloat = 100

    enum Bracket {
        static let inset: CGFloat = 10
        static let length: CGFloat = 24
        static let thickness: CGFloat = 3
        static let cornerRadius: CGFloat = 6
    }

    enum LegacyViewfinder {
        static let gridStep: CGFloat = 40
    }

    enum Silhouette {
        static let card = CGSize(width: 48, height: 86)
        static let cardLineWidth: CGFloat = 10
        static let guideLineWidth: CGFloat = 4
        static let person = CGSize(width: 165, height: 297)
        static let closeUp = CGSize(width: 168, height: 252)
        static let group = CGSize(width: 62, height: 112)
        static let groupGap: CGFloat = 14
    }
}
