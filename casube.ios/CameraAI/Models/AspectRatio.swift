import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Photo aspect ratio. Drives both the viewfinder preview box and the post-capture
/// crop. Persisted across launches (see CameraStore).
enum AspectRatio: String, CaseIterable, Identifiable {
    case r4_3 = "4:3"
    case r16_9 = "16:9"
    case r1_1 = "1:1"

    var id: String { rawValue }

    /// Portrait width/height ratio of the preview box (4:3 photo → 3/4 box, etc.).
    var previewRatio: CGFloat {
        switch self {
        case .r4_3: 3.0 / 4.0
        case .r16_9: 9.0 / 16.0
        case .r1_1: 1.0
        }
    }

    /// Long side / short side (4:3 → 4/3).
    var longOverShort: CGFloat {
        switch self {
        case .r4_3: 4.0 / 3.0
        case .r16_9: 16.0 / 9.0
        case .r1_1: 1.0
        }
    }

    /// Width / height of the preview box: tall when the phone is upright, wide when it
    /// is held sideways (the photo keeps its ratio, turned with the phone).
    func boxRatio(isLandscape: Bool) -> CGFloat {
        isLandscape ? longOverShort : previewRatio
    }

    /// Centered crop rect for a captured image of `size`, honoring this ratio.
    /// Works for both portrait and landscape source buffers by matching the
    /// long/short side to the ratio's long/short side.
    func cropRect(for size: CGSize) -> CGRect {
        let isPortrait = size.height >= size.width
        let target = isPortrait
            ? CGSize(width: 1, height: longOverShort)
            : CGSize(width: longOverShort, height: 1)

        let scale = min(size.width / target.width, size.height / target.height)
        let cropSize = CGSize(width: target.width * scale, height: target.height * scale)
        return CGRect(
            x: (size.width - cropSize.width) / 2,
            y: (size.height - cropSize.height) / 2,
            width: cropSize.width,
            height: cropSize.height
        )
    }
}
