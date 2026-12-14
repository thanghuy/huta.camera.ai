import SwiftUI

/// The face of a round icon button: a 34pt filled circle with an SF Symbol. Wrapped by
/// `IconCircleButton`, and by `ShareLink` labels that must look the same.
struct IconCircle: View {
    let systemName: String
    var tint: Color = AppColor.Text.primary
    var fill: Color = AppColor.Control.fill
    /// Liquid Glass instead of the flat fill (camera controls). A non-default `fill`
    /// (menu open) tints the glass.
    var isGlass = false

    var body: some View {
        let face = Image(systemName: systemName)
            .iconStyle(.topBar)
            .foregroundStyle(tint)
            .frame(width: Sizes.iconButton, height: Sizes.iconButton)
        if isGlass {
            face.glassSurface(in: Circle(), tint: fill == AppColor.Control.fill ? nil : fill, fallback: fill)
        } else {
            face.background(fill, in: Circle())
        }
    }
}
