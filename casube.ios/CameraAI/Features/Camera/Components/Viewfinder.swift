import SwiftUI

/// The preview box of the sideways camera: the largest rectangle of the selected ratio
/// that fits between the landscape columns, lying down (16:9 → 480×270), on black, with
/// 12pt corners. Upright the preview runs edge to edge instead (`CameraLayout`).
struct Viewfinder<Content: View>: View {
    let aspectRatio: AspectRatio
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geometry in
            let box = boxSize(in: geometry.size)
            content
                .frame(width: box.width, height: box.height)
                .background(AppColor.Surface.preview)
                .clipShape(RoundedRectangle(cornerRadius: Radius.viewfinder, style: .continuous))
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .padding(AppLayout.CameraLandscape.viewfinderPadding)
        .background(AppColor.Surface.viewfinder)
    }

    private func boxSize(in space: CGSize) -> CGSize {
        let ratio = aspectRatio.boxRatio(isLandscape: true)
        let width = min(space.width, space.height * ratio)
        return CGSize(width: width, height: width / ratio)
    }
}
