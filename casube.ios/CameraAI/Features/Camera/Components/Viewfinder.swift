import SwiftUI

/// The preview box: the largest rectangle of the selected ratio that fits the space
/// (366×488 for 4:3 on a 390pt screen), on black, with 12pt corners. Everything inside
/// (camera preview, mask, guide frame, pills) is `content`, sized to the box.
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
        .padding(.horizontal, AppLayout.Camera.viewfinderHorizontal)
        .padding(.vertical, AppLayout.Camera.viewfinderVertical)
        .background(AppColor.Surface.viewfinder)
    }

    private func boxSize(in space: CGSize) -> CGSize {
        let ratio = aspectRatio.previewRatio
        let width = min(space.width, space.height * ratio)
        return CGSize(width: width, height: width / ratio)
    }
}
