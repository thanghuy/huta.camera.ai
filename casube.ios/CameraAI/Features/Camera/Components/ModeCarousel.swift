import SwiftUI

/// A scrolling list of options that snaps the selected one to the middle, like the
/// mode dial of the system camera. The selection changes only once scrolling has fully
/// stopped (`ModeCarouselPolicy`), so flicking past several options does not apply each.
/// Tapping an option scrolls it to the middle and selects it.
///
/// Used by `ModeStrip` (horizontal, upright) and `ModeList` (vertical, sideways), which
/// only say how one item looks.
struct ModeCarousel<Value: Hashable, Item: View>: View {
    let axis: Axis
    let values: [Value]
    /// Width (horizontal) or height (vertical) of one item.
    let itemLength: CGFloat
    var spacing: CGFloat = 0
    @Binding var selection: Value
    var isLocked = false
    @ViewBuilder let item: (Value, _ isSelected: Bool) -> Item

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The item at the middle of the viewport, tracked while scrolling.
    @State private var centered: Value?
    @State private var isScrolling = false
    @State private var viewport: CGFloat = 0

    var body: some View {
        ScrollView(axis == .horizontal ? .horizontal : .vertical) {
            stack
                .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $centered, anchor: .center)
        .contentMargins(
            axis == .horizontal ? .horizontal : .vertical,
            ModeCarouselPolicy.edgeInset(viewport: viewport, item: itemLength),
            for: .scrollContent
        )
        .scrollDisabled(isLocked)
        .onGeometryChange(for: CGFloat.self) { proxy in
            axis == .horizontal ? proxy.size.width : proxy.size.height
        } action: { length in
            viewport = length
        }
        .onScrollPhaseChange { _, phase in
            isScrolling = phase != .idle
            if phase == .idle { settle() }
        }
        .onAppear { centered = selection }
        // Changed elsewhere (group toast, restored mode, the other orientation): follow it.
        .onChange(of: selection) { _, value in
            guard centered != value else { return }
            scroll(to: value)
        }
        .onChange(of: isLocked) { _, _ in settle() }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(L10n.Camera.A11y.shotModes))
        .accessibilityHint(Text(L10n.Camera.A11y.shotModesHint))
    }

    @ViewBuilder
    private var stack: some View {
        switch axis {
        case .horizontal:
            HStack(spacing: spacing) { items }
        case .vertical:
            VStack(spacing: spacing) { items }
        }
    }

    private var items: some View {
        ForEach(values, id: \.self) { value in
            let isSelected = value == selection
            Button {
                scroll(to: value)
                // A jump without animation may not report a scroll phase: settle now too.
                settle(centeredOn: value)
            } label: {
                item(value, isSelected)
                    .frame(
                        width: axis == .horizontal ? itemLength : nil,
                        height: axis == .vertical ? itemLength : nil
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isLocked && !isSelected)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .id(value)
        }
    }

    private func scroll(to value: Value) {
        withAnimation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion)) {
            centered = value
        }
    }

    /// Scrolling stopped: select the middle item, or go back to the selection.
    private func settle(centeredOn value: Value? = nil) {
        switch ModeCarouselPolicy.outcome(
            selected: selection,
            centered: value ?? centered,
            isScrolling: value == nil && isScrolling,
            isLocked: isLocked
        ) {
        case .none:
            break
        case .select(let picked):
            selection = picked
        case .revert(to: let kept):
            scroll(to: kept)
        }
    }
}

#if DEBUG
#Preview("20 items") {
    @Previewable @State var selection = 3
    ModeCarousel(axis: .horizontal, values: Array(0..<20), itemLength: AppLayout.Camera.modeItemWidth, selection: $selection) { value, isSelected in
        Text(verbatim: "\(value)")
            .textStyle(.control)
            .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.primary)
            .frame(height: Sizes.touchTarget)
    }
    .background(AppColor.Surface.base)
}
#endif
