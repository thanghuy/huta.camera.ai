import SwiftUI

/// Named animations and timings (design tokens `motion-*`).
///
/// Reduce Motion: slides, scales and bobs become a short crossfade and loops stop.
/// Views read `@Environment(\.accessibilityReduceMotion)` and pass it to
/// `Motion.resolve(_:reduceMotion:)`; looping animations check `Motion.loops(reduceMotion:)`.
enum Motion {
    enum Timing {
        /// Guide frame, preview aspect change, mode strip slide.
        static let frame: Double = 0.35
        /// Shot-mode thumbnail grow/fade on selection.
        static let mode: Double = 0.3
        /// Shutter core round ↔ square.
        static let shutter: Double = 0.25
        /// One bob of the "move this way" arrow (repeats).
        static let nudge: Double = 1.2
        /// Brackets following a person: one detection interval, so each glide ends as the next box arrives.
        static let track: Double = 0.12
        /// Crossfades — also the Reduce Motion replacement for everything above.
        static let fade: Double = 0.2
        /// One step of the onboarding demo (far → close → perfect): half hold, half change.
        static let demoStep: Double = 1.2
    }

    /// Guide frame / preview box / mode strip: cubic-bezier(.2, .8, .2, 1).
    static let frame = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: Timing.frame)
    /// Corner brackets gliding after a moving person (linear: no lunge on every detection).
    static let track = Animation.linear(duration: Timing.track)
    /// Shot-mode thumbnail selection.
    static let mode = Animation.easeOut(duration: Timing.mode)
    /// Shutter core shape change.
    static let shutter = Animation.easeInOut(duration: Timing.shutter)
    /// Half of one arrow bob (out or back); a `PhaseAnimator` loops it (off with Reduce Motion).
    static let nudge = Animation.easeInOut(duration: Timing.nudge / 2)
    /// Small appear/disappear: pills, menus, toasts, match-state color changes.
    static let fade = Animation.easeInOut(duration: Timing.fade)
    /// Onboarding mini viewfinder: holds each match state, then changes (loops; off with Reduce Motion).
    static let demo = Animation.easeInOut(duration: Timing.demoStep / 2).delay(Timing.demoStep / 2)

    /// The animation to use given the Reduce Motion setting: anything that moves
    /// becomes a crossfade.
    static func resolve(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? fade : animation
    }

    /// Whether looping animations (arrow bob, onboarding mini viewfinder) may run.
    static func loops(reduceMotion: Bool) -> Bool { !reduceMotion }
}
