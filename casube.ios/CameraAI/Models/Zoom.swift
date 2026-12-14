import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
// Chip labels live in `L10n.Camera.Zoom` (UI layer).

/// Zoom chips in the viewfinder (design: 0.5 · 1× · 2, decision D3).
/// `displayFactor` is the optical-style multiplier shown to the user; `CameraController`
/// translates it to `videoZoomFactor` (relative to the widest lens on virtual devices).
enum Zoom: String, CaseIterable, Identifiable {
    case x0_5 = "0.5x"
    case x1 = "1x"
    case x2 = "2x"

    var id: String { rawValue }

    var displayFactor: CGFloat {
        switch self {
        case .x0_5: 0.5
        case .x1: 1
        case .x2: 2
        }
    }

    /// The chips to show: 0.5 needs an ultra-wide lens, which the front camera never has.
    static func options(isFrontCamera: Bool, hasUltraWide: Bool) -> [Zoom] {
        isFrontCamera || !hasUltraWide ? [.x1, .x2] : allCases
    }

    /// `self` if it is still offered, otherwise 1× (e.g. 0.5 after flipping to the front camera).
    func available(in options: [Zoom]) -> Zoom {
        options.contains(self) ? self : .x1
    }
}
