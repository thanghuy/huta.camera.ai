import SwiftUI

/// Layer 2 — SEMANTIC colors. Views use only these.
///
/// One dark theme plus an Increase Contrast variant: roles with two values are built with
/// `Color(_:highContrast:)` and switch automatically. Values: design v2 `tokens.json`
/// (copied to `docs/plan-new-flow-v2.md`, appendix B.1).
enum AppColor {
    /// Backgrounds and fills.
    enum Surface {
        /// Onboarding, permission screens, camera chrome (top bar, mode strip).
        static let base = Palette.graphite900
        /// Viewfinder area and the review screen: pure black so the photo stands out.
        static let viewfinder = Palette.black
        /// Inside the preview box before the camera delivers frames.
        static let preview = Palette.ink930
        /// Bottom sheets, dialogs, the aspect-ratio menu, empty photo tiles.
        static let raised = Palette.graphite800
        /// Text and controls floating over the camera image (status pill, zoom, countdown).
        static let overlay = Color(Palette.graphite900.opacity(0.88), highContrast: Palette.black.opacity(0.92))
        /// Hint toast over the preview — reads more clearly than the status pill.
        static let overlayStrong = Color(Palette.graphite900.opacity(0.94), highContrast: Palette.black.opacity(0.94))

        // LEGACY (v1) – xoá ở GĐ 8
        static let light = Palette.white
        static let camera = Palette.charcoal960
        static let menu = Palette.charcoal850
        static let chip = Palette.sand150
        static let chipSelected = Palette.charcoal900
        static let selected = Palette.yellow500
    }

    /// Fills of round icon buttons and chips on dark surfaces.
    enum Control {
        /// 34pt top-bar buttons, chips when off.
        static let fill = Color(Palette.white.opacity(0.12), highContrast: Palette.white.opacity(0.22))
        /// 50pt buttons beside the shutter (gallery, flip).
        static let fillStrong = Color(Palette.white.opacity(0.16), highContrast: Palette.white.opacity(0.28))
        /// Unselected list rows (shot-mode list in onboarding).
        static let row = Color(Palette.white.opacity(0.06), highContrast: Palette.white.opacity(0.12))
        /// Round button whose menu is open ("…").
        static let fillActive = Color(Palette.white.opacity(0.32), highContrast: Palette.white.opacity(0.44))
    }

    /// The shutter button's white core.
    enum Shutter {
        static let core = Palette.white
        /// Gap ring between the core and the match ring; the checkmark when matched.
        static let coreRing = Palette.graphite900
    }

    /// Text and icons on dark surfaces.
    enum Text {
        static let primary = Palette.white
        /// Paragraphs, secondary links ("Bỏ qua", "Để sau"), unselected mode labels.
        static let secondary = Color(Palette.white.opacity(0.72), highContrast: Palette.white.opacity(0.88))
        /// Small notes under buttons (privacy note, save status).
        static let tertiary = Color(Palette.white.opacity(0.56), highContrast: Palette.white.opacity(0.78))
    }

    enum Border {
        /// Hairline dividers between content blocks.
        static let subtle = Color(Palette.white.opacity(0.12), highContrast: Palette.white.opacity(0.28))
        /// Outline buttons ("CHỤP LẠI", "CHỤP THỦ CÔNG").
        static let strong = Color(Palette.white.opacity(0.32), highContrast: Palette.white.opacity(0.6))
        /// Thin ring around the onboarding illustration card.
        static let card = Palette.white.opacity(0.08)

        // LEGACY (v1) – xoá ở GĐ 8
        static let hairline = Palette.sand200
        static let selected = Palette.yellow500
    }

    /// Brand accent. Only two meanings: the primary action, and "selected".
    enum Accent {
        static let base = Palette.yellow500
        /// Pressed state of accent buttons and links.
        static let pressed = Palette.yellow300
        /// Text and icons on an accent fill (never white).
        static let on = Palette.ink900
        /// Selected list row background (with a 1.5pt accent inset ring).
        static let tint = Palette.yellow500.opacity(0.12)
        /// Selected zoom chip background.
        static let tintStrong = Palette.yellow500.opacity(0.2)
        /// Circle behind illustration icons (permission screens, sheets).
        static let badge = Palette.yellow500.opacity(0.16)
        /// Thin ring around the group-suggestion toast.
        static let ring = Palette.yellow500.opacity(0.6)
    }

    /// Match-state colors (+ light variants for the shutter ring's conic sweep).
    /// Consumed only through `MatchState`'s style — no view picks a match color itself.
    enum Match {
        static let none = Color(Palette.stone500, highContrast: Palette.stone300)
        static let noneLight = Palette.stone300
        static let far = Palette.red500
        static let farLight = Palette.red300
        static let close = Palette.mist100
        static let closeLight = Palette.white
        static let perfect = Palette.green500
        static let perfectLight = Palette.green300
        /// Glow ring around the guide frame once matched.
        static let perfectGlow = Palette.green500.opacity(0.28)
    }

    /// Something is blocked: the camera-denied illustration.
    enum Danger {
        static let base = Palette.red500
        /// Circle behind the denied illustration.
        static let badge = Palette.red500.opacity(0.16)
    }

    /// Something worked: the "Đã lưu vào Ảnh" checkmark.
    enum Success {
        static let base = Palette.green500
    }

    /// Low light: guide frame, sun icon, the suggested flash button.
    enum Warning {
        static let lowlight = Palette.amber500
        static let lowlightLight = Palette.amber300
    }

    /// Translucent layers over content.
    enum Overlay {
        /// Behind dialogs and bottom sheets.
        static let scrim = Palette.black.opacity(0.6)
        /// Darkened (and blurred) preview outside the guide frame.
        static let viewfinderMask = Palette.black.opacity(0.8)
        /// Blur under `viewfinderMask` (design: blur 16 behind 80% black).
        static let viewfinderBlur: Material = .ultraThinMaterial
        /// Shadow that keeps the bobbing guide arrow readable on any background.
        static let arrowShadow = Palette.black.opacity(0.8)
        /// Inside the countdown ring, behind the digits.
        static let countdownFill = Palette.black.opacity(0.45)
        /// 3×3 grid over the preview.
        static let grid = Color(Palette.white.opacity(0.35), highContrast: Palette.white.opacity(0.55))
        /// Popover and toast drop shadows.
        static let shadow = Palette.black.opacity(0.4)
        /// Onboarding illustration card drop shadow.
        static let shadowStrong = Palette.black.opacity(0.45)

        // LEGACY (v1) – xoá ở GĐ 8
        static let gridLine = Palette.white.opacity(Opacity.gridLine)
        static let thirdsLine = Palette.white.opacity(Opacity.dimmed)
        static let controlFill = Palette.white.opacity(Opacity.controlFill)
        static let thumbIcon = Palette.white.opacity(Opacity.thumbIcon)
        static let cardShade = Palette.charcoal900.opacity(Opacity.cardShade)
    }

    /// Person silhouettes (onboarding illustrations, shot-mode thumbnails).
    static let figure = Palette.mist200

    // MARK: - LEGACY (v1 light theme) – xoá ở GĐ 8

    enum Brand {
        static let primary = Palette.yellow500
        static let ink = Palette.charcoal900
    }

    enum Foreground {
        static let primary = Palette.charcoal900
        static let secondary = Palette.sand500
        static let onDark = Palette.white
        static let onPrimary = Palette.charcoal900
        static let onInk = Palette.yellow500
        static let accent = Palette.yellow500
        static let eyebrow = Palette.yellow600
    }

    static let photoPlaceholders = Palette.placeholderThumbs
}
