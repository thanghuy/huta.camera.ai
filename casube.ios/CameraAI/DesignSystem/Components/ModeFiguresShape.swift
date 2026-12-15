import SwiftUI

/// The silhouettes of one shot mode, laid out in the shape's rect. Geometry is part of
/// the drawing (like `SilhouetteShape`'s path), expressed as fractions of the rect.
/// What to draw comes from the mode's `ShotSpec` row: the figure is cut where the mode
/// cuts, drawn once per required person, at the row's thumbnail size.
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
        /// Center of the figures as a fraction of the width (a third line for those modes).
        let anchor: CGFloat
    }

    private static let wholeBody = CGRect(x: 0, y: 0, width: 200, height: 360)
    private static let toWaist = CGRect(x: 0, y: 0, width: 200, height: 236)
    private static let headAndShoulders = CGRect(x: 44, y: 6, width: 112, height: 150)
    /// Horizontal step between neighbouring figures, as a fraction of one figure's width.
    private static let step: CGFloat = 0.7

    private var arrangement: Arrangement {
        let spec = mode.spec
        return Arrangement(
            crop: Self.crop(for: spec.cropPoint),
            count: spec.requiredPeople,
            height: spec.thumbnail.height,
            bottomGap: spec.thumbnail.bottomGap,
            anchor: spec.anchor.fraction
        )
    }

    /// Part of the silhouette that matches a cut-off point.
    private static func crop(for point: CropPoint?) -> CGRect {
        switch point {
        case .belowFeet, nil: wholeBody
        case .waist: toWaist
        case .shoulders: headAndShoulders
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
        // Centered on the anchor (middle or a third line), kept inside the thumbnail.
        let groupLeft = min(
            max(rect.minX, rect.minX + rect.width * layout.anchor - groupWidth / 2),
            max(rect.minX, rect.maxX - groupWidth)
        )

        var path = Path()
        for index in 0..<layout.count where layout.height > 0 {
            let cell = CGRect(
                x: groupLeft + stride * CGFloat(index),
                y: originY,
                width: width,
                height: height
            )
            path.addPath(figure.path(in: cell))
        }
        return path
    }
}
