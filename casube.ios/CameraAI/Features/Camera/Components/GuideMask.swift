import SwiftUI

/// Dims the preview outside the guide frame, so the frame reads as a window while the
/// rest of the scene stays visible. `frame` is normalized to the preview and animates.
struct GuideMask: View {
    let frame: CGRect

    var body: some View {
        GuideCutoutShape(frame: frame)
            .fill(AppColor.Overlay.viewfinderMask, style: FillStyle(eoFill: true))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
