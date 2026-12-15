// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

import CoreGraphics

/// The arithmetic of the shot-mode carousel (`ModeCarousel`): which item is in the middle
/// and where a scroll has to come to rest to put an item there. All positions are along the
/// scroll axis, in the scrolled content's coordinates, so items may have different lengths
/// (chips as wide as their text) and the answer is never "unknown" the way an id read back
/// from the scroll view can be.
enum ModeCarouselGeometry {
    /// One item's extent along the scroll axis.
    struct Span: Equatable {
        var start: CGFloat
        var length: CGFloat

        var mid: CGFloat { start + length / 2 }
    }

    /// Index of the item whose middle is nearest to `point`; the earlier one on a tie.
    /// `nil` when there are no items.
    static func nearestIndex(to point: CGFloat, in spans: [Span]) -> Int? {
        var best: Int?
        var bestDistance = CGFloat.infinity
        for (index, span) in spans.enumerated() {
            let distance = abs(span.mid - point)
            if distance < bestDistance {
                best = index
                bestDistance = distance
            }
        }
        return best
    }

    /// The visible rect's start that puts `span`'s middle in the middle of the viewport.
    static func origin(centering span: Span, viewport: CGFloat) -> CGFloat {
        span.mid - viewport / 2
    }

    /// Where a scroll that was heading for `proposed` (the visible rect's start) should come
    /// to rest: the item nearest to the middle of that rect, centered. `nil` without items.
    static func snappedOrigin(proposed: CGFloat, viewport: CGFloat, spans: [Span]) -> CGFloat? {
        guard let index = nearestIndex(to: proposed + viewport / 2, in: spans) else { return nil }
        return origin(centering: spans[index], viewport: viewport)
    }

    /// Space before the first and after the last item so that either can sit in the middle.
    static func edgePadding(
        viewport: CGFloat,
        first: CGFloat,
        last: CGFloat
    ) -> (leading: CGFloat, trailing: CGFloat) {
        (max(0, (viewport - first) / 2), max(0, (viewport - last) / 2))
    }
}
