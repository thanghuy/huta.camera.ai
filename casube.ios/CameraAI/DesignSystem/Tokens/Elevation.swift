import SwiftUI

/// Named drop shadows. Apply with `.elevation(.menu)`.
/// (Not called `ShadowStyle` — SwiftUI already has a type with that name.)
struct Elevation {
    let color: Color
    let radius: CGFloat
    var x: CGFloat = 0
    var y: CGFloat = 0
}

extension Elevation {
    /// Floating popup menus.
    static let menu = Elevation(color: AppColor.Overlay.shadow, radius: 12, y: 8)
}
