import SwiftUI

/// Rule-of-thirds grid over the preview (when "Lưới" is on).
struct GridOverlay: View {
    var body: some View {
        GridLinesShape()
            .stroke(AppColor.Overlay.grid, lineWidth: Sizes.Stroke.hairline)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
