import SwiftUI

/// The face of a round icon button: a 34pt filled circle with an SF Symbol. Wrapped by
/// `IconCircleButton`, and by `ShareLink` labels that must look the same.
struct IconCircle: View {
    let systemName: String
    var tint: Color = AppColor.Text.primary
    var fill: Color = AppColor.Control.fill

    var body: some View {
        Image(systemName: systemName)
            .iconStyle(.topBar)
            .foregroundStyle(tint)
            .frame(width: Sizes.iconButton, height: Sizes.iconButton)
            .background(fill, in: Circle())
    }
}
