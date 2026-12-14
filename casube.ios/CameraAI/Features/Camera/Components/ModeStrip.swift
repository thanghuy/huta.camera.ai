import SwiftUI

/// The shot modes above the shutter: all of them at once, equal columns, nothing to
/// scroll. The selected one is tinted with an accent ring.
struct ModeStrip: View {
    @Binding var selection: ShotMode

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(ShotMode.allCases) { mode in
                item(mode)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(L10n.Camera.A11y.shotModes))
    }

    private func item(_ mode: ShotMode) -> some View {
        let isSelected = mode == selection
        return Button {
            selection = mode
        } label: {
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
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
