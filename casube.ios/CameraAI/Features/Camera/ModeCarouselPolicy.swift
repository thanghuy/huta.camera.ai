// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

import CoreGraphics

/// When the shot-mode carousel (`ModeCarousel`) may change the mode. The carousel only
/// picks a mode once scrolling has fully stopped, so flicking past several modes does
/// not reconfigure the pipeline for each of them.
enum ModeCarouselPolicy {
    enum Outcome<Value: Equatable>: Equatable {
        /// Nothing to do (still scrolling, or the centered item is already selected).
        case none
        /// Select the centered item.
        case select(Value)
        /// The carousel may not change the mode now: scroll back to the selected item.
        case revert(to: Value)
    }

    /// What to do with the item at the center of the carousel.
    static func outcome<Value: Equatable>(
        selected: Value,
        centered: Value?,
        isScrolling: Bool,
        isLocked: Bool
    ) -> Outcome<Value> {
        guard !isScrolling else { return .none }
        // Stopped between items (unknown center): put the selection back in the middle.
        guard let centered else { return .revert(to: selected) }
        guard centered != selected else { return .none }
        return isLocked ? .revert(to: selected) : .select(centered)
    }

    /// Whether the mode is frozen in this capture phase. While a photo is being taken
    /// or reviewed it is; a countdown is not (changing the mode cancels it, as before).
    static func isLocked(_ phase: CaptureFlow.Phase) -> Bool {
        switch phase {
        case .aiming, .countdown: false
        case .capturing, .reviewing: true
        }
    }

    /// Space before the first and after the last item so either can sit in the middle.
    static func edgeInset(viewport: CGFloat, item: CGFloat) -> CGFloat {
        max(0, (viewport - item) / 2)
    }
}
