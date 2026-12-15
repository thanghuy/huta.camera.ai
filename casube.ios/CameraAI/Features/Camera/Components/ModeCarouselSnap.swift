import SwiftUI

/// Where a scroll of the shot-mode carousel comes to rest: the item nearest to the middle of
/// the place it was heading for, centered. The arithmetic is `ModeCarouselGeometry`.
/// (`.viewAligned` can't do this: it lines up the *start* of an item, which only centers
/// items that are all the same length.) A flick still carries on past several items.
struct ModeCarouselSnap: ScrollTargetBehavior {
    let axis: Axis
    /// Every item's extent in the scrolled content, in order. Empty until they are measured.
    let spans: [ModeCarouselGeometry.Span]

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let horizontal = axis == .horizontal
        let viewport = horizontal ? context.containerSize.width : context.containerSize.height
        let proposed = horizontal ? target.rect.minX : target.rect.minY
        guard let origin = ModeCarouselGeometry.snappedOrigin(proposed: proposed, viewport: viewport, spans: spans) else {
            return
        }
        if horizontal {
            target.rect.origin.x = origin
        } else {
            target.rect.origin.y = origin
        }
    }
}
