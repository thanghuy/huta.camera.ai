import SwiftUI
import UIKit

/// Endless strip of the five shot modes above the shutter. Five items fit across; the
/// selected one sits in the middle with an accent ring, the others shrink and fade.
/// Swipe (any number of items) or tap an item to select; the strip slides, then quietly
/// jumps back to the middle copy so it never runs out. VoiceOver: one adjustable element.
struct ModeCarousel: View {
    @Binding var selection: ShotMode

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Index of the selected item in the repeated track.
    @State private var position: Int
    @State private var stripWidth: CGFloat = 0
    /// Finger travel during a swipe; animates back to 0 with the slide.
    @State private var dragOffset: CGFloat = 0

    private static let modes = ShotMode.allCases
    private static let visibleItems = AppLayout.Camera.modeStripVisibleItems
    private static let trackLength = modes.count * AppLayout.Camera.modeStripCopies

    init(selection: Binding<ShotMode>) {
        _selection = selection
        _position = State(initialValue: Self.middleIndex(of: selection.wrappedValue))
    }

    var body: some View {
        let itemWidth = stripWidth / CGFloat(Self.visibleItems)
        let centerSlot = CGFloat(Self.visibleItems / 2)
        HStack(spacing: 0) {
            ForEach(0..<Self.trackLength, id: \.self) { index in
                item(index, width: itemWidth)
            }
        }
        .offset(x: -(CGFloat(position) - centerSlot) * itemWidth + dragOffset)
        // `minWidth: 0` keeps the strip as wide as offered. Without it the frame grows with the
        // long track, `stripWidth` (and so `itemWidth`) grows again, and layout ends in NaN.
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .clipped()
        .contentShape(Rectangle())
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { stripWidth = $0 }
        .highPriorityGesture(swipe(itemWidth: itemWidth))
        .onChange(of: selection) { _, mode in
            // Changed from outside (onboarding, group suggestion, launch argument).
            guard Self.mode(at: position) != mode else { return }
            withAnimation(slide) { position = Self.middleIndex(of: mode) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(L10n.Camera.A11y.shotModes))
        .accessibilityValue(Text(selection.label))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: select(position + 1)
            case .decrement: select(position - 1)
            @unknown default: break
            }
        }
    }

    // MARK: Items

    private func item(_ index: Int, width: CGFloat) -> some View {
        let mode = Self.mode(at: index)
        let isSelected = index == position
        return Button {
            select(index)
        } label: {
            VStack(spacing: Spacing.s6) {
                ModeThumbnail(mode: mode)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.modeThumbnail, style: .continuous)
                            .strokeBorder(isSelected ? AppColor.Accent.base : Color.clear, lineWidth: Sizes.Stroke.selected)
                    }
                    .scaleEffect(isSelected ? 1 : Sizes.Thumbnail.unselectedScale)
                    .opacity(isSelected ? 1 : Opacity.unselectedMode)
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

    private func swipe(itemWidth: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: Spacing.s10)
            .onChanged { value in dragOffset = value.translation.width }
            .onEnded { value in
                let travel = -value.translation.width
                guard itemWidth > 0, abs(travel) > AppLayout.Camera.modeSwipeThreshold else {
                    withAnimation(slide) { dragOffset = 0 }
                    return
                }
                // At least one item per swipe past the threshold.
                let steps = Int((travel / itemWidth).rounded())
                select(position + (steps != 0 ? steps : (travel > 0 ? 1 : -1)))
            }
    }

    private func select(_ index: Int) {
        let target = min(max(index, 0), Self.trackLength - 1)
        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(slide) {
            position = target
            dragOffset = 0
            selection = Self.mode(at: target)
        } completion: {
            recenter()
        }
    }

    /// Jumps (without animation) to the same mode in the middle copy.
    private func recenter() {
        let middle = Self.middleIndex(of: selection)
        guard position != middle else { return }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { position = middle }
    }

    private static func mode(at index: Int) -> ShotMode {
        modes[((index % modes.count) + modes.count) % modes.count]
    }

    private static func middleIndex(of mode: ShotMode) -> Int {
        (AppLayout.Camera.modeStripCopies / 2) * modes.count + (modes.firstIndex(of: mode) ?? 0)
    }
}
