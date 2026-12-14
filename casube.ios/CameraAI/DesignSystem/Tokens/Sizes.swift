import CoreGraphics

/// Fixed component dimensions (not on the spacing scale — these are the sizes of
/// things, kept exact from the mockup). Silhouette path geometry lives in
/// `SilhouetteShape` / `CameraMode.figureViewBox`, not here.
enum Sizes {
    /// Square/round action buttons (photo library, flip camera) — HIG touch target.
    static let actionButton: CGFloat = 44
    /// Round pose-library button next to the mode chips.
    static let libraryButton: CGFloat = 38
    /// Round close button in sheet headers.
    static let closeButton: CGFloat = 30
    /// Onboarding primary CTA height.
    static let ctaHeight: CGFloat = 54
    /// Colored dot in the match badge.
    static let matchDot: CGFloat = 6
    /// Minimum width of the aspect-ratio popup.
    static let aspectMenuMinWidth: CGFloat = 76
    /// Pose card thumbnail height.
    static let poseCardThumbHeight: CGFloat = 100

    enum Shutter {
        static let outer: CGFloat = 76
        static let inner: CGFloat = 58
    }

    enum Grabber {
        static let width: CGFloat = 36
        static let height: CGFloat = 4
    }

    enum Stroke {
        /// Hairline grid lines.
        static let hairline: CGFloat = 1
        /// Viewfinder border, selected card outline, scanline thickness.
        static let regular: CGFloat = 2
        /// Viewfinder dashed border pattern (dash, gap) when nobody is detected.
        static let dash: [CGFloat] = [7, 5]
    }

    enum Bracket {
        static let inset: CGFloat = 10
        static let length: CGFloat = 24
        static let thickness: CGFloat = 3
        static let cornerRadius: CGFloat = 6
    }

    enum Viewfinder {
        /// Background grid cell size.
        static let gridStep: CGFloat = 40
    }

    enum Silhouette {
        static let onboarding = CGSize(width: 140, height: 252)
        static let onboardingLineWidth: CGFloat = 6
        static let card = CGSize(width: 48, height: 86)
        static let cardLineWidth: CGFloat = 10
        /// Live guide overlay in the viewfinder.
        static let guideLineWidth: CGFloat = 4
        /// Per-mode guide sizes (see `CameraMode`).
        static let person = CGSize(width: 165, height: 297)
        static let closeUp = CGSize(width: 168, height: 252)
        static let group = CGSize(width: 62, height: 112)
        static let groupGap: CGFloat = 14
    }
}
