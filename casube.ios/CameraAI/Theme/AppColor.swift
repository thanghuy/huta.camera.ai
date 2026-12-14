import SwiftUI

/// Layer 2 — SEMANTIC colors. Views use only these.
/// Each role maps to a `Palette` entry; retheme by changing the mapping here.
enum AppColor {
    enum Brand {
        static let primary = Palette.yellow500
        static let primaryDeep = Palette.yellow600
        static let ink = Palette.charcoal900
    }

    /// Backgrounds and fills.
    enum Surface {
        /// Light screens and bottom sheets.
        static let light = Palette.white
        /// Camera screen backdrop.
        static let camera = Palette.charcoal960
        /// Inside the viewfinder before/without a live preview.
        static let viewfinder = Palette.charcoal930
        /// Floating dark menu (aspect-ratio popup).
        static let menu = Palette.charcoal850
        /// Unselected chip / round icon button on light surfaces.
        static let chip = Palette.sand150
        /// Selected chip on light surfaces.
        static let chipSelected = Palette.charcoal900
        /// Selected chip / menu row on dark surfaces.
        static let selected = Palette.yellow500
    }

    /// Text and icon colors.
    enum Foreground {
        /// Main text on light surfaces.
        static let primary = Palette.charcoal900
        /// Secondary / muted text.
        static let secondary = Palette.sand500
        /// Text and icons on dark surfaces.
        static let onDark = Palette.white
        /// Text on a yellow (selected) fill.
        static let onPrimary = Palette.charcoal900
        /// Text on an ink (selected) fill.
        static let onInk = Palette.yellow500
        /// Yellow accent icons on dark surfaces.
        static let accent = Palette.yellow500
        /// Small uppercase brand eyebrow on light surfaces.
        static let eyebrow = Palette.yellow600
    }

    enum Border {
        /// Sheet grabber and hairline dividers.
        static let hairline = Palette.sand200
        /// Selected card outline.
        static let selected = Palette.yellow500
    }

    /// Translucent colors layered over content.
    enum Overlay {
        static let gridLine = Palette.white.opacity(Opacity.gridLine)
        static let thirdsLine = Palette.white.opacity(Opacity.dimmed)
        static let controlFill = Palette.white.opacity(Opacity.controlFill)
        static let thumbIcon = Palette.white.opacity(Opacity.thumbIcon)
        static let cardShade = Palette.charcoal900.opacity(Opacity.cardShade)
        static let shadow = Palette.black.opacity(Opacity.shadow)
    }

    /// Match-state colors (grey / red / yellow / green + light variants).
    /// Consumed only through `MatchState.config`.
    enum Match {
        static let none = Palette.sand400
        static let noneLight = Palette.sand300
        static let far = Palette.red500
        static let farLight = Palette.red300
        static let close = Palette.yellow500
        static let closeLight = Palette.yellow300
        static let perfect = Palette.green500
        static let perfectLight = Palette.green300
    }

    /// Stub thumbnails in the photo-library sheet.
    static let photoPlaceholders = Palette.placeholderThumbs
}
