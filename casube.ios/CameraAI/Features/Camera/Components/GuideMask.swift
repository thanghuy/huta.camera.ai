import SwiftUI

/// Darkens and blurs the preview outside the guide frame (80% black over a blur), so the
/// frame reads as a window. `frame` is normalized to the preview and animates.
struct GuideMask: View {
    let frame: CGRect

    var body: some View {
        ZStack {
            Rectangle().fill(AppColor.Overlay.viewfinderBlur)
            AppColor.Overlay.viewfinderMask
        }
        .mask {
            GuideCutoutShape(frame: frame)
                .fill(style: FillStyle(eoFill: true))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
