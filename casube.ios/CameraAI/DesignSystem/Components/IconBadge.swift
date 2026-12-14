import SwiftUI

/// Illustration glyph centered in a tinted circle (permission screens, sheets, dialogs).
struct IconBadge: View {
    let systemName: String
    var diameter: CGFloat = Sizes.permissionBadge
    var iconStyle: IconStyle = .badge
    /// Glyph color; the circle is a translucent version of it.
    var tint: Color = AppColor.Accent.base
    var fill: Color = AppColor.Accent.badge

    var body: some View {
        Image(systemName: systemName)
            .iconStyle(iconStyle)
            .foregroundStyle(tint)
            .frame(width: diameter, height: diameter)
            .background(fill, in: Circle())
            .accessibilityHidden(true)
    }
}
