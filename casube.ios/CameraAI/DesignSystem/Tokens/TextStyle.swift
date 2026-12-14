import SwiftUI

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
