import SwiftUI

/// Rule-of-thirds grid: two vertical and two horizontal lines. Stroke it with
/// `Sizes.Stroke.hairline` (viewfinder grid, onboarding demo).
struct GridLinesShape: Shape {
    /// Cells per side.
    var divisions = 3

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 1..<divisions {
            let fraction = CGFloat(index) / CGFloat(divisions)
            let x = rect.minX + rect.width * fraction
            let y = rect.minY + rect.height * fraction
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path
    }
}
