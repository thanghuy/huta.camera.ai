import SwiftUI

/// The shot modes as a column (landscape camera): thumbnail + name per row, scrolling
/// up and down and snapping the selected row to the middle (`ModeCarousel`); a mode is
/// picked once scrolling stops. The selected row is tinted with an accent ring.
struct ModeList: View {
    @Binding var selection: ShotMode
    var isLocked = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ModeCarousel(
            axis: .vertical,
            values: ShotMode.allCases,
            itemLength: Sizes.touchTarget,
            spacing: AppLayout.CameraLandscape.modeRowGap,
            selection: $selection,
            isLocked: isLocked
        ) { mode, isSelected in
            row(mode, isSelected: isSelected)
        }
        .padding(.horizontal, AppLayout.CameraLandscape.modeColumnPadding)
    }

    private func row(_ mode: ShotMode, isSelected: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.landscapeModeRow, style: .continuous)
        return HStack(spacing: AppLayout.CameraLandscape.modeLabelGap) {
            ModeThumbnail(
                mode: mode,
                size: Sizes.Thumbnail.landscape,
                cornerRadius: Radius.landscapeThumbnail,
                isGlass: true,
                tint: isSelected ? AppColor.Accent.tintStrong : nil,
                figureOpacity: isSelected ? 1 : Opacity.unselectedMode
            )
            .overlay {
                RoundedRectangle(cornerRadius: Radius.landscapeThumbnail, style: .continuous)
                    .strokeBorder(isSelected ? AppColor.Accent.base : Color.clear, lineWidth: Sizes.Stroke.selected)
            }
            Text(mode.label)
                .textStyle(.control)
                .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.secondary)
                .lineLimit(1)
                .minimumScaleFactor(ButtonScale.minimumTextScale)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppLayout.CameraLandscape.modeRowHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isSelected ? AppColor.Accent.tint : Color.clear, in: shape)
        .contentShape(shape)
        .animation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion), value: isSelected)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var mode = ShotMode.halfBody
    ModeList(selection: $mode)
        .frame(width: AppLayout.CameraLandscape.modeColumn)
        .background(AppColor.Surface.base)
}
#endif
