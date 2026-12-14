import SwiftUI

/// The whole rect minus a rounded hole where the guide frame is. Fill it with
/// `FillStyle(eoFill: true)` to darken everything outside the frame.
/// `frame` is normalized (0…1) to the shape's rect and animates.
struct GuideCutoutShape: Shape {
    var frame: CGRect
    var cornerRadius: CGFloat = Radius.guideFrame

    var animatableData: CGRect.AnimatableData {
        get { frame.animatableData }
        set { frame.animatableData = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        let hole = CGRect(
            x: rect.minX + frame.minX * rect.width,
            y: rect.minY + frame.minY * rect.height,
            width: frame.width * rect.width,
            height: frame.height * rect.height
        )
        path.addRoundedRect(in: hole, cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: .continuous)
        return path
    }
}
