import SwiftUI
import UIKit

/// The five shot modes as a column (landscape camera): thumbnail + name per row; the
/// selected row is tinted with an accent ring on its thumbnail, the others fade.
struct ModeList: View {
    @Binding var selection: ShotMode

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: AppLayout.CameraLandscape.modeRowGap) {
            ForEach(ShotMode.allCases) { mode in
                row(mode)
            }
        }
        .padding(.horizontal, AppLayout.CameraLandscape.modeColumnPadding)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(L10n.Camera.A11y.shotModes))
    }

    private func row(_ mode: ShotMode) -> some View {
        let isSelected = mode == selection
        let shape = RoundedRectangle(cornerRadius: Radius.landscapeModeRow, style: .continuous)
        return Button {
            guard !isSelected else { return }
            UISelectionFeedbackGenerator().selectionChanged()
            selection = mode
        } label: {
            HStack(spacing: AppLayout.CameraLandscape.modeLabelGap) {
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
            .frame(minHeight: Sizes.touchTarget)
            .background(isSelected ? AppColor.Accent.tint : Color.clear, in: shape)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
