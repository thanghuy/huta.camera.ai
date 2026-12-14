#if DEBUG
import SwiftUI
import UIKit

/// Placeholder photos for previews and the `--review` / `--save-error` launch arguments
/// (the simulator has no camera).
extension CapturedPhoto {
    /// Long side of the placeholder image, in pixels.
    private static let sampleLongSide: CGFloat = 1200

    static func sample(
        mode: ShotMode = .fullBody,
        ratio: AspectRatio,
        isSaved: Bool = false
    ) -> CapturedPhoto {
        // Portrait, like a photo taken in the portrait UI.
        let size = CGSize(width: sampleLongSide * ratio.previewRatio, height: sampleLongSide)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(AppColor.Surface.raised).setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        let sample = MatchState.perfect.devSample
        return CapturedPhoto(
            image: image,
            mode: mode,
            ratio: ratio,
            matchState: sample.state,
            percent: sample.percent,
            isSaved: isSaved
        )
    }
}
#endif
