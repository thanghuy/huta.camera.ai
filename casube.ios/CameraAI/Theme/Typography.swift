import SwiftUI
import CoreText

/// Inter is the design font (bundled as OTF resources, registered at launch —
/// no UIAppFonts Info.plist entry needed). Falls back to the system font if
/// registration ever fails.
enum AppFont {
    enum Face: String, CaseIterable {
        case regular = "Inter-Regular"
        case medium = "Inter-Medium"
        case semibold = "Inter-SemiBold"
        case bold = "Inter-Bold"
    }

    private static var registered = false

    static func registerFonts() {
        guard !registered else { return }
        registered = true
        for face in Face.allCases {
            guard let url = Bundle.main.url(forResource: face.rawValue, withExtension: "otf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    static func font(_ face: Face, size: CGFloat) -> Font { .custom(face.rawValue, size: size) }

    // Legacy helpers — kept while views migrate to `TextStyle` (phase C), then removed.
    static func regular(_ size: CGFloat) -> Font { font(.regular, size: size) }
    static func medium(_ size: CGFloat) -> Font { font(.medium, size: size) }
    static func semibold(_ size: CGFloat) -> Font { font(.semibold, size: size) }
    static func bold(_ size: CGFloat) -> Font { font(.bold, size: size) }
}

/// The type scale. Off-scale sizes from the mockup are snapped to the nearest step
/// (13.5 → 13, 14 → 15).
enum FontSize {
    static let caption: CGFloat = 11
    static let label: CGFloat = 12
    static let callout: CGFloat = 13
    static let body: CGFloat = 15
    static let headline: CGFloat = 16
    static let title: CGFloat = 18
    static let display: CGFloat = 30
}

/// A named text style: face + size + tracking + extra line spacing.
/// Apply with `.textStyle(.label)`.
struct TextStyle {
    let face: AppFont.Face
    let size: CGFloat
    var tracking: CGFloat = 0
    var lineSpacing: CGFloat = 0

    var font: Font { AppFont.font(face, size: size) }
}

extension TextStyle {
    /// Onboarding headline.
    static let display = TextStyle(face: .medium, size: FontSize.display, lineSpacing: FontSize.display * 0.15)
    /// Bottom-sheet titles.
    static let title = TextStyle(face: .medium, size: FontSize.title)
    /// Primary CTA label.
    static let headline = TextStyle(face: .medium, size: FontSize.headline)
    /// Paragraph copy.
    static let body = TextStyle(face: .regular, size: FontSize.body, lineSpacing: FontSize.body * 0.5)
    /// Emphasized single line at body size (e.g. permission title).
    static let bodyEmphasis = TextStyle(face: .medium, size: FontSize.body)
    /// Menu rows, filter chips, toast, card titles, small buttons.
    static let callout = TextStyle(face: .medium, size: FontSize.callout)
    /// Compact controls: zoom chips, aspect button, viewfinder hint.
    static let label = TextStyle(face: .medium, size: FontSize.label)
    /// Uppercase mode chips (0.02em tracking).
    static let labelCaps = TextStyle(face: .medium, size: FontSize.label, tracking: FontSize.label * 0.02)
    /// Uppercase brand eyebrow ("CAMERA.AI").
    static let eyebrow = TextStyle(face: .medium, size: FontSize.label, tracking: 1)
    /// Secondary small paragraph.
    static let footnote = TextStyle(face: .regular, size: FontSize.label)
    /// Smallest labels: match badge, card subtitle, dev chips.
    static let caption = TextStyle(face: .medium, size: FontSize.caption)
}

/// SF Symbol sizes. Off-scale sizes snap to the nearest step (9 → 10, 13 → 14,
/// 15 → 16, 17/20 → 18).
enum IconSize {
    static let xs: CGFloat = 10
    static let sm: CGFloat = 12
    static let md: CGFloat = 14
    static let lg: CGFloat = 16
    static let xl: CGFloat = 18
    static let hero: CGFloat = 28
}

/// A named SF Symbol style: point size + weight. Apply with `.iconStyle(.toolbar)`.
struct IconStyle {
    let size: CGFloat
    var weight: Font.Weight = .regular

    var font: Font { .system(size: size, weight: weight) }
}

extension IconStyle {
    /// Disclosure chevron next to a value.
    static let chevron = IconStyle(size: IconSize.xs, weight: .bold)
    /// Close (xmark) / confirm (checkmark) glyphs.
    static let control = IconStyle(size: IconSize.sm, weight: .bold)
    /// Icon inline with label-size text, or over a thumbnail.
    static let inline = IconStyle(size: IconSize.sm, weight: .medium)
    /// Icon inside a small square button (photo-library thumb).
    static let button = IconStyle(size: IconSize.md, weight: .medium)
    /// Top bar and round action buttons.
    static let toolbar = IconStyle(size: IconSize.lg, weight: .medium)
    /// Viewfinder direction arrows.
    static let guide = IconStyle(size: IconSize.xl, weight: .bold)
    /// Large empty-state glyph.
    static let hero = IconStyle(size: IconSize.hero)
}
