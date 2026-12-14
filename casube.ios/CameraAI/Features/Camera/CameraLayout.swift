import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Where the preview sits on the upright camera screen, inside the safe area. It always
/// reaches both screen edges (like the system camera): the top bar and the bottom
/// controls take their own room when there is some, and lie over the picture when the
/// ratio is too tall for that.
enum CameraLayout {
    static func previewFrame(in container: CGSize, topBar: CGFloat, ratio: AspectRatio) -> CGRect {
        var width = container.width
        var height = width / ratio.previewRatio
        if height > container.height {
            height = container.height
            width = height * ratio.previewRatio
        }
        // The square sits in the middle of the room a 4:3 picture takes.
        let slot = ratio == .r1_1 ? container.width / AspectRatio.r4_3.previewRatio : height
        var y = topBar + max(0, slot - height) / 2
        y = max(0, min(y, container.height - height))
        return CGRect(x: (container.width - width) / 2, y: y, width: width, height: height)
    }

    /// How much of the preview's bottom edge is under the bottom controls.
    static func bottomOverlap(preview: CGRect, container: CGSize, controlsHeight: CGFloat) -> CGFloat {
        max(0, preview.maxY - (container.height - controlsHeight))
    }
}
