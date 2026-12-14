import SwiftUI

/// Strip of the five shot modes above the shutter: a horizontal `ScrollView` that snaps
/// one mode to the middle (`.viewAligned` + content margins of two items a side). Five
/// items fit across; the selected one sits in the middle with an accent ring, the others
/// shrink and fade. Scroll (system momentum, rubber-banding at both ends) or tap a mode to
/// select it. VoiceOver: one adjustable element.
struct ModeCarousel: View {
    @Binding var selection: ShotMode

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Where the strip is scrolled; its view id is the mode under the middle.
    @State private var position = ScrollPosition(idType: ShotMode.self)
    @State private var stripWidth: CGFloat = 0

    private static let modes = ShotMode.allCases
    private static let visibleItems = AppLayout.Camera.modeStripVisibleItems

    var body: some View {
        let itemWidth = stripWidth / CGFloat(Self.visibleItems)
        ScrollView(.horizontal) {
            GlassGroup {
                HStack(spacing: 0) {
                    // Ids are the modes themselves (not `ShotMode.id`), so `ScrollPosition` can find them.
                    ForEach(Self.modes, id: \.self) { mode in
                        item(mode, width: itemWidth)
                    }
                }
                .scrollTargetLayout()
            }
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
        .scrollPosition($position, anchor: .center)
        // Two items of room a side so the first and last modes can reach the middle.
        .contentMargins(.horizontal, itemWidth * CGFloat(Self.visibleItems / 2), for: .scrollContent)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { stripWidth = $0 }
        .onChange(of: stripWidth) {
            // Items and margins were resized: put the selected mode back in the middle.
            position.scrollTo(id: selection, anchor: .center)
        }
        .onScrollPhaseChange { _, phase in
            // Only once the strip has settled: the mode that stopped in the middle.
            guard phase == .idle, let mode = position.viewID(type: ShotMode.self), mode != selection else { return }
            selection = mode
        }
        .onChange(of: selection) { _, mode in
            // Changed from outside (onboarding, group suggestion, launch argument).
            guard position.viewID(type: ShotMode.self) != mode else { return }
            scroll(to: mode)
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(L10n.Camera.A11y.shotModes))
        .accessibilityValue(Text(selection.label))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(by: 1)
            case .decrement: step(by: -1)
            @unknown default: break
            }
        }
    }

    // MARK: Items

    private func item(_ mode: ShotMode, width: CGFloat) -> some View {
        let isSelected = mode == selection
        return Button {
            scroll(to: mode)
        } label: {
            VStack(spacing: Spacing.s6) {
                // Resized, not `scaleEffect`: scaling leaves the glass out of step with its content.
                ModeThumbnail(
                    mode: mode,
                    size: isSelected ? Sizes.Thumbnail.mode : Sizes.Thumbnail.mode * Sizes.Thumbnail.unselectedScale,
                    isGlass: true,
                    tint: isSelected ? AppColor.Accent.tintStrong : nil,
                    figureOpacity: isSelected ? 1 : Opacity.unselectedMode
                )
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.modeThumbnail, style: .continuous)
                            .strokeBorder(isSelected ? AppColor.Accent.base : Color.clear, lineWidth: Sizes.Stroke.selected)
                    }
                    .frame(height: Sizes.Thumbnail.mode)
                Text(mode.label)
                    .textStyle(.control)
                    .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(ButtonScale.minimumTextScale)
            }
            .frame(width: width)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion), value: isSelected)
    }

    // MARK: Selection

    private var slide: Animation { Motion.resolve(Motion.frame, reduceMotion: reduceMotion) }

    private func step(by offset: Int) {
        guard let index = Self.modes.firstIndex(of: selection) else { return }
        let target = Self.modes[min(max(index + offset, 0), Self.modes.count - 1)]
        scroll(to: target)
    }

    private func scroll(to mode: ShotMode) {
        withAnimation(slide) { position.scrollTo(id: mode, anchor: .center) }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var mode = ShotMode.halfBody
    ModeCarousel(selection: $mode)
        .background(AppColor.Surface.base)
}
#endif
