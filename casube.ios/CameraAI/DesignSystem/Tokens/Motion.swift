import SwiftUI

/// Named animations and timings. Durations snap to the scale
/// (0.15 / 0.18 / 0.2 → fast).
enum Motion {
    enum Timing {
        static let fast: Double = 0.2
        static let standard: Double = 0.3
        static let slow: Double = 0.5
        /// One full scanline sweep.
        static let scanline: Double = 2.6
        /// How long the "Đã lưu" toast stays visible.
        static let toastVisible: Duration = .milliseconds(1600)
    }

    /// Open/close of popups and menus.
    static let menu = Animation.easeOut(duration: Timing.fast)
    /// Small appear/disappear (toast, stopping a pulse).
    static let fade = Animation.easeInOut(duration: Timing.fast)
    /// Match-state and aspect-ratio transitions.
    static let state = Animation.easeInOut(duration: Timing.standard)
    /// Repeating attention pulse (side arrow, perfect-match shutter).
    static let pulse = Animation.easeInOut(duration: Timing.slow).repeatForever(autoreverses: true)
    /// Endless scanline sweep.
    static let scanline = Animation.linear(duration: Timing.scanline).repeatForever(autoreverses: false)

    /// Toast entrance/exit.
    static let toastTransition: AnyTransition = .opacity.combined(with: .scale(scale: 0.9))
}
