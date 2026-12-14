import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// The guide frame drawn on the preview: where the subject should stand.
/// Normalized to the preview box (0…1, origin top-left, y down) so it works for any
/// on-screen size and for matching against normalized pose points.
struct GuideFrame: Equatable {
    let rect: CGRect

    init(rect: CGRect) {
        self.rect = rect
    }

    /// From the design table, which lists `[left, top, width, height]` in percent of the preview.
    init(percentLeft left: CGFloat, top: CGFloat, width: CGFloat, height: CGFloat) {
        rect = CGRect(x: left / 100, y: top / 100, width: width / 100, height: height / 100)
    }

    /// The frame in points inside a preview of `size`.
    func rect(in size: CGSize) -> CGRect {
        CGRect(
            x: rect.minX * size.width,
            y: rect.minY * size.height,
            width: rect.width * size.width,
            height: rect.height * size.height
        )
    }
}
