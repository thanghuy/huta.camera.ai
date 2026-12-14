import SwiftUI

/// Square thumbnail of a shot mode: filled silhouettes cropped like the mode frames
/// them (whole body / to the waist / face and shoulders; two or three people).
/// Drawn, not an image (decision Q3). Used by the onboarding list (52) and the camera
/// mode strip (58).
struct ModeThumbnail: View {
    let mode: ShotMode
    var size: CGFloat = Sizes.Thumbnail.mode
    var cornerRadius: CGFloat = Radius.modeThumbnail

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ModeFiguresShape(mode: mode)
            .fill(AppColor.figure)
            .frame(width: size, height: size)
            .background(AppColor.Surface.raised)
            .clipShape(shape)
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview {
    HStack(spacing: Spacing.s8) {
        ForEach(ShotMode.allCases) { ModeThumbnail(mode: $0) }
    }
    .padding(AppLayout.Screen.gutter)
    .background(AppColor.Surface.base)
}
#endif
