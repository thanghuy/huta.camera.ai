import SwiftUI

/// The silhouettes of one shot mode, laid out in the shape's rect. Geometry is part of
/// the drawing (like `SilhouetteShape`'s path), expressed as fractions of the rect.
struct ModeFiguresShape: Shape {
    let mode: ShotMode

    private struct Arrangement {
        /// Part of the 200×360 silhouette to show (SVG-style viewBox).
        let crop: CGRect
        let count: Int
        /// Figure height as a fraction of the thumbnail height.
        let height: CGFloat
        /// Gap under the figures as a fraction of the height (0 = cut by the bottom edge).
        let bottomGap: CGFloat
    }

    private static let wholeBody = CGRect(x: 0, y: 0, width: 200, height: 360)
    private static let toWaist = CGRect(x: 0, y: 0, width: 200, height: 236)
    private static let headAndShoulders = CGRect(x: 44, y: 6, width: 112, height: 150)
    /// Horizontal step between neighbouring figures, as a fraction of one figure's width.
    private static let step: CGFloat = 0.7

    private var arrangement: Arrangement {
        switch mode {
        case .free: Arrangement(crop: Self.wholeBody, count: 0, height: 0, bottomGap: 0)
        case .fullBody: Arrangement(crop: Self.wholeBody, count: 1, height: 0.84, bottomGap: 0.06)
        case .halfBody: Arrangement(crop: Self.toWaist, count: 1, height: 0.86, bottomGap: 0)
        case .closeUp: Arrangement(crop: Self.headAndShoulders, count: 1, height: 0.9, bottomGap: 0)
        case .couple: Arrangement(crop: Self.toWaist, count: 2, height: 0.62, bottomGap: 0)
        case .group: Arrangement(crop: Self.toWaist, count: 3, height: 0.46, bottomGap: 0)
        }
    }

    func path(in rect: CGRect) -> Path {
        let layout = arrangement
        let height = rect.height * layout.height
        let width = height * layout.crop.width / layout.crop.height
        let stride = width * Self.step
        let groupWidth = width + stride * CGFloat(layout.count - 1)
        let originY = rect.maxY - height - rect.height * layout.bottomGap
        let figure = SilhouetteShape(viewBox: layout.crop)

        var path = Path()
        for index in 0..<layout.count where layout.height > 0 {
            let cell = CGRect(
                x: rect.midX - groupWidth / 2 + stride * CGFloat(index),
                y: originY,
                width: width,
                height: height
            )
            path.addPath(figure.path(in: cell))
        }
        return path
    }
}
