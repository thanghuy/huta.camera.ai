import SwiftUI
import CoreText

/// Design fonts: Barlow Condensed (display, buttons, labels) and Barlow (body copy),
/// Regular 400 only, bundled as TTF resources (SIL OFL, see `Resources/Fonts/OFL.txt`)
/// and registered at launch — no UIAppFonts Info.plist entry needed.
/// Status pills and badges use the system font (SF). If registration ever fails,
/// `Font.custom` falls back to the system font.
enum AppFont {
    enum Face: CaseIterable {
        /// Barlow Condensed — headings, buttons, eyebrows, controls, countdown.
        case display
        /// Barlow — paragraphs and captions.
        case body
        /// SF — text floating over the camera image (status pill, badges).
        case system

        /// PostScript name of the bundled font file; nil for the system font.
        var postScriptName: String? {
            switch self {
            case .display: "BarlowCondensed-Regular"
            case .body: "Barlow-Regular"
            case .system: nil
            }
        }
    }

    private static var registered = false

    static func registerFonts() {
        guard !registered else { return }
        registered = true
        for face in Face.allCases {
            guard let name = face.postScriptName,
                  let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    /// Font for a face at a design size, scaled with Dynamic Type relative to `textStyle`.
    static func font(_ face: Face, size: CGFloat, relativeTo textStyle: Font.TextStyle) -> Font {
        guard let name = face.postScriptName else { return .system(size: size) }
        return .custom(name, size: size, relativeTo: textStyle)
    }
}
