import SwiftUI

/// The shot modes above the shutter: a strip that scrolls sideways and snaps the
/// selected mode to the middle (`ModeCarousel`); it is picked once scrolling stops.
/// The selected one is tinted with an accent ring. New modes just appear in it.
struct ModeStrip: View {
    @Binding var selection: ShotMode
    var isLocked = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ModeCarousel(
            axis: .horizontal,
            values: ShotMode.allCases,
            itemLength: AppLayout.Camera.modeItemWidth,
            selection: $selection,
            isLocked: isLocked
        ) { mode, isSelected in
            item(mode, isSelected: isSelected)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func item(_ mode: ShotMode, isSelected: Bool) -> some View {
        VStack(spacing: Spacing.s6) {
            ModeThumbnail(
                mode: mode,
                size: Sizes.Thumbnail.mode,
                isGlass: true,
                tint: isSelected ? AppColor.Accent.tintStrong : nil,
                figureOpacity: isSelected ? 1 : Opacity.unselectedMode
            )
            .overlay {
                RoundedRectangle(cornerRadius: Radius.modeThumbnail, style: .continuous)
                    .strokeBorder(isSelected ? AppColor.Accent.base : Color.clear, lineWidth: Sizes.Stroke.selected)
            }
            Text(mode.label)
                .textStyle(.control)
                .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.primary)
                .lineLimit(1)
                .minimumScaleFactor(ButtonScale.minimumTextScale)
        }
        .padding(.horizontal, Spacing.s2)
        .animation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion), value: isSelected)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var mode = ShotMode.halfBody
    ModeStrip(selection: $mode)
        .background(AppColor.Surface.base)
}
#endif
