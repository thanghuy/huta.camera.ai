import SwiftUI

/// Static properties can't live inside the generic `ModeCarousel`, so the coordinate space is here.
private enum ModeCarouselSpace {
    static let content = NamedCoordinateSpace.named("ModeCarouselContent")
}

/// A scrolling list of options that snaps one to the middle, like the mode dial of the system
/// camera. Items may be as long as their content. Two things are tracked separately:
///
/// - the item nearest to the middle **while scrolling** (`highlighted`): it is drawn as
///   selected at once and ticks the haptic as it passes, but nothing else reacts;
/// - the `selection`, which changes only once scrolling has fully stopped
///   (`ModeCarouselPolicy`), so flicking past several options does not apply each of them.
///
/// Which item is in the middle comes from the items' measured extents and the scroll
/// position (`ModeCarouselGeometry`), never from an id read back from the scroll view, so it
/// always has an answer. Tapping an item selects it right away and scrolls it to the middle.
///
/// Used by `ModeStrip` (horizontal, upright) and `ModeList` (vertical, sideways), which only
/// say how one item looks.
struct ModeCarousel<Value: Hashable, Item: View>: View {
    typealias Span = ModeCarouselGeometry.Span

    let axis: Axis
    let values: [Value]
    var spacing: CGFloat = 0
    @Binding var selection: Value
    var isLocked = false
    @ViewBuilder let item: (Value, _ isSelected: Bool) -> Item

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Each item's extent in the scrolled content, once measured.
    @State private var spans: [Value: Span] = [:]
    /// Length of the visible part along the axis.
    @State private var viewport: CGFloat = 0
    /// The item nearest to the middle while the user scrolls; nil otherwise.
    @State private var highlighted: Value?
    @State private var isScrolling = false
    /// An item we are scrolling to ourselves (tap, revert): the highlight stays off the
    /// items passed on the way.
    @State private var target: Value?
    /// The middle of the visible part, kept outside the view state: it changes every frame.
    @State private var visible = VisibleMiddle()
    /// The first centering is done; until then the strip is hidden so it doesn't jump.
    @State private var isPlaced = false
    /// The selection really is in the middle. A jump made before the content had its edge
    /// padding is clamped to 0, so until this is true every change of the content's size
    /// tries again.
    @State private var isCentered = false
    @State private var position = ScrollPosition()

    private var horizontal: Bool { axis == .horizontal }
    /// What is drawn as selected.
    private var shown: Value { highlighted ?? selection }

    var body: some View {
        ScrollView(horizontal ? .horizontal : .vertical) {
            stack
                .padding(horizontal ? .leading : .top, padding.leading)
                .padding(horizontal ? .trailing : .bottom, padding.trailing)
                .coordinateSpace(ModeCarouselSpace.content)
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(ModeCarouselSnap(axis: axis, spans: orderedSpans ?? []))
        .scrollPosition($position)
        .scrollDisabled(isLocked)
        .opacity(isPlaced ? 1 : 0)
        .onGeometryChange(for: CGFloat.self) { [isHorizontal = horizontal] proxy in
            isHorizontal ? proxy.size.width : proxy.size.height
        } action: { length in
            viewport = length
        }
        .onScrollGeometryChange(for: ScrollInfo.self) { geometry in
            ScrollInfo(rect: geometry.visibleRect, content: geometry.contentSize)
        } action: { _, info in
            visible.value = middle(of: info.rect)
            follow()
            converge()
        }
        .onScrollPhaseChange { _, phase, context in
            isScrolling = phase != .idle
            switch phase {
            case .idle: settle(atMiddle: middle(of: context.geometry.visibleRect))
            case .tracking, .interacting: target = nil // the user took over
            default: break
            }
        }
        // Measured, or the viewport changed (first layout, rotation): put the selection back in the middle.
        .onChange(of: Layout(viewport: viewport, spans: orderedSpans)) { _, layout in
            guard layout.spans != nil, !isScrolling else { return }
            place()
        }
        // Changed elsewhere (group toast, restored mode, the other orientation): follow it.
        .onChange(of: selection) { _, value in
            highlighted = nil
            guard centeredValue(atMiddle: visible.value) != value else { return }
            scroll(to: value, animated: true)
        }
        .onChange(of: isLocked) { _, _ in
            highlighted = nil
            scroll(to: selection, animated: true)
        }
        .sensoryFeedback(.selection, trigger: shown)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(L10n.Camera.A11y.shotModes))
        .accessibilityHint(Text(L10n.Camera.A11y.shotModesHint))
    }

    @ViewBuilder
    private var stack: some View {
        if horizontal {
            HStack(spacing: spacing) { items }
        } else {
            VStack(spacing: spacing) { items }
        }
    }

    private var items: some View {
        ForEach(values, id: \.self) { value in
            Button {
                choose(value)
            } label: {
                item(value, value == shown)
                    .contentShape(Rectangle())
            }
            .buttonStyle(RestingButtonStyle())
            .disabled(isLocked && value != selection)
            .accessibilityAddTraits(value == selection ? .isSelected : [])
            .onGeometryChange(for: Span.self) { [isHorizontal = horizontal] proxy in
                let frame = proxy.frame(in: ModeCarouselSpace.content)
                return isHorizontal
                    ? Span(start: frame.minX, length: frame.width)
                    : Span(start: frame.minY, length: frame.height)
            } action: { span in
                spans[value] = span
            }
        }
    }

    // MARK: Geometry

    /// Every item's extent in order, or nil until all of them are measured.
    private var orderedSpans: [Span]? {
        let ordered = values.compactMap { spans[$0] }
        return ordered.count == values.count && !ordered.isEmpty ? ordered : nil
    }

    /// Space before the first and after the last item so either can sit in the middle.
    private var padding: (leading: CGFloat, trailing: CGFloat) {
        guard let spans = orderedSpans, let first = spans.first, let last = spans.last else { return (0, 0) }
        return ModeCarouselGeometry.edgePadding(viewport: viewport, first: first.length, last: last.length)
    }

    private func middle(of rect: CGRect) -> CGFloat {
        horizontal ? rect.midX : rect.midY
    }

    private func centeredValue(atMiddle point: CGFloat) -> Value? {
        guard let ordered = orderedSpans,
              let index = ModeCarouselGeometry.nearestIndex(to: point, in: ordered) else { return nil }
        return values[index]
    }

    // MARK: Events

    /// The user is scrolling: the item in the middle looks selected.
    private func follow() {
        guard isScrolling, target == nil, !isLocked else { return }
        let value = centeredValue(atMiddle: visible.value)
        if highlighted != value { highlighted = value }
    }

    /// After a (re)layout: until the selection is in the middle, jump to it again whenever the
    /// content changes size, since the first jump may have gone out of range.
    private func converge() {
        guard !isCentered, !isScrolling, let span = spans[selection], viewport > 0 else { return }
        if abs(visible.value - span.mid) < 1 {
            isCentered = true
        } else {
            scroll(to: selection, animated: false)
        }
    }

    /// Puts the selection in the middle without animation. The scroll view ignores a jump made
    /// while its content is still being laid out (the edge padding arrives a pass after the
    /// first measurement), so the jump is repeated until the scroll position confirms it.
    private func place() {
        isCentered = false
        scroll(to: selection, animated: false)
        isPlaced = true
        Task { @MainActor in
            for _ in 0..<10 {
                try? await Task.sleep(for: .milliseconds(50))
                if isCentered || isScrolling { return }
                scroll(to: selection, animated: false)
            }
        }
    }

    /// A tap: select now and bring the item to the middle.
    private func choose(_ value: Value) {
        guard !isLocked || value == selection else { return }
        highlighted = nil
        selection = value
        scroll(to: value, animated: true)
    }

    /// Scrolling stopped: select the item in the middle, or go back to the selection.
    private func settle(atMiddle point: CGFloat) {
        target = nil
        highlighted = nil
        switch ModeCarouselPolicy.outcome(
            selected: selection,
            centered: centeredValue(atMiddle: point),
            isScrolling: false,
            isLocked: isLocked
        ) {
        case .none:
            break
        case .select(let picked):
            selection = picked
        case .revert(to: let kept):
            scroll(to: kept, animated: true)
        }
    }

    private func scroll(to value: Value, animated: Bool) {
        guard let span = spans[value], viewport > 0 else { return }
        let origin = max(0, ModeCarouselGeometry.origin(centering: span, viewport: viewport))
        let move = { if horizontal { position.scrollTo(x: origin) } else { position.scrollTo(y: origin) } }
        if animated, isPlaced {
            target = value
            withAnimation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion), move)
        } else {
            move() // a jump may not report a scroll phase, so there is nothing to clear later
        }
    }

    // MARK: Helpers

    /// What decides where the selection has to be scrolled to.
    private struct Layout: Equatable {
        var viewport: CGFloat
        var spans: [Span]?
    }

    /// What the scroll view reports: where it looks and how big its content is.
    private struct ScrollInfo: Equatable {
        var rect: CGRect
        var content: CGSize
    }

    /// A box that can change without redrawing the carousel.
    private final class VisibleMiddle {
        var value: CGFloat = 0
    }

    /// No pressed look: the item under a finger that is about to scroll must not light up.
    private struct RestingButtonStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
        }
    }
}

#if DEBUG
#Preview("Chips of different lengths") {
    @Previewable @State var selection = 3
    ModeCarousel(axis: .horizontal, values: Array(0..<20), spacing: Spacing.s8, selection: $selection) { value, isSelected in
        Text(verbatim: String(repeating: "A", count: 2 + value % 5))
            .textStyle(.control)
            .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.primary)
            .frame(height: Sizes.touchTarget)
    }
    .background(AppColor.Surface.base)
}
#endif
