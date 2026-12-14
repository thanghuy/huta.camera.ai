import SwiftUI
import CoreText

/// Inter is the design font (bundled as OTF resources, registered at launch —
/// no UIAppFonts Info.plist entry needed). Falls back to the system font if
/// registration ever fails.
enum AppFont {
    enum Face: String, CaseIterable {
        case regular = "Inter-Regular"
        case medium = "Inter-Medium"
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
}
