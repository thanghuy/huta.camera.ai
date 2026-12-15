import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Computes a guide frame from a `ShotSpec`: headroom and height from the ratio's layout,
/// width from the person's on-screen shape (or the side margin), centered on the spec's
/// anchor (the middle or a third line).
enum GuideFrameBuilder {
    /// The free mode has no frame; the full box stands in for "everything".
    private static let fullBox = GuideFrame(percentLeft: 0, top: 0, width: 100, height: 100)

    /// Share of the box height left free at the bottom for the controls laid over the
    /// preview. A frame must end above `1 - bottomSafeInset`.
    static func bottomSafeInset(for ratio: AspectRatio) -> CGFloat {
        switch ratio {
        case .r4_3: 0.12
        case .r16_9: 0.35
        case .r1_1: 0.10
        }
    }

    /// Guide frame for an aspect ratio, upright.
    static func frame(for spec: ShotSpec, ratio: AspectRatio) -> GuideFrame {
        if let manual = spec.manualFrames[FrameKey(ratio: ratio, isLandscape: false)] { return manual }
        guard let layout = spec.layout(for: ratio) else { return fullBox }
        let width = width(for: layout, spec: spec, boxRatio: ratio.previewRatio)
        return GuideFrame(rect: CGRect(x: left(width: width, anchor: spec.anchor), y: layout.top, width: width, height: layout.height))
    }

    /// Guide frame in the preview box, upright or held sideways. Sideways frames keep the
    /// height and top of the square (1:1) frame, its shape on screen and its anchor: in a box
    /// `A` times as wide as it is tall, the width shrinks to `width / A`.
    static func frame(for spec: ShotSpec, ratio: AspectRatio, isLandscape: Bool) -> GuideFrame {
        // A square box looks the same either way.
        guard isLandscape, ratio != .r1_1, spec.base != nil else { return frame(for: spec, ratio: ratio) }
        if let manual = spec.manualFrames[FrameKey(ratio: ratio, isLandscape: true)] { return manual }
        let square = frame(for: spec, ratio: .r1_1).rect
        let width = square.width / ratio.longOverShort
        return GuideFrame(rect: CGRect(x: left(width: width, anchor: spec.anchor), y: square.minY, width: width, height: square.height))
    }

    /// Left edge that centers the frame on the anchor line, kept inside the box.
    static func left(width: CGFloat, anchor: HorizontalAnchor) -> CGFloat {
        min(max(0, anchor.fraction - width / 2), max(0, 1 - width))
    }

    private static func width(for layout: LayoutParams, spec: ShotSpec, boxRatio: CGFloat) -> CGFloat {
        if let margin = layout.sideMargin { return 1 - 2 * margin }
        // On-screen width = aspect × on-screen height; as a fraction of the box width.
        let aspect = spec.subjectAspect ?? 1
        return min(1, layout.height * aspect / boxRatio)
    }
}
