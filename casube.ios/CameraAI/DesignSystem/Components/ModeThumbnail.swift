import SwiftUI

/// Square thumbnail of a shot mode: filled silhouettes cropped like the mode frames
/// them (whole body / to the waist / face and shoulders; two or three people).
/// Drawn, not an image (decision Q3). Used by the onboarding list (52) and the camera
/// mode strip (58). `isGlass` puts the figures on Liquid Glass (the camera's mode
/// pickers); otherwise on the raised surface.
struct ModeThumbnail: View {
    let mode: ShotMode
    var size: CGFloat = Sizes.Thumbnail.mode
    var cornerRadius: CGFloat = Radius.modeThumbnail
    var isGlass = false
    /// Tint of the glass (the selected mode).
    var tint: Color?
    var figureOpacity: Double = 1

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let figures = ModeFiguresShape(mode: mode)
            .fill(AppColor.figure)
            .opacity(figureOpacity)
            .frame(width: size, height: size)
            .clipShape(shape)
            .overlay {
                // The free mode has nobody to draw.
                if !mode.isGuided {
                    Image(systemName: Icon.freeMode)
                        .iconStyle(.sideButton)
                        .foregroundStyle(AppColor.figure)
                        .opacity(figureOpacity)
                }
            }
        Group {
            if isGlass {
                figures.glassSurface(in: shape, tint: tint, fallback: AppColor.Surface.raised)
            } else {
                figures.background(AppColor.Surface.raised, in: shape)
            }
        }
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
