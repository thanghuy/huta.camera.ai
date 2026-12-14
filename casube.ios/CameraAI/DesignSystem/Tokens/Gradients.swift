import SwiftUI

/// Named gradients. Design v2 has one: the shutter's conic ring.
enum Gradients {
    /// Conic shutter ring for a match color pair (color → light → color), CSS
    /// `conic-gradient(from 180deg)`: it starts at the bottom.
    static func shutterRing(color: Color, light: Color) -> AngularGradient {
        AngularGradient(
            colors: [color, light, color],
            center: .center,
            startAngle: .degrees(90),
            endAngle: .degrees(450)
        )
    }
}
