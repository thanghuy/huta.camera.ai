import Foundation

/// PURE "hold the pose" timer for auto-capture. Fed once per scored frame with
/// the SMOOTHED state; fires after the pose has been `.perfect` continuously for
/// `holdDuration`, then stays quiet for `cooldown` after any shot (auto or manual).
/// Single-threaded use only (lives on the video queue inside FramePipeline).
struct AutoCaptureTimer {
    var holdDuration: TimeInterval = 0.8
    var cooldown: TimeInterval = 2.5

    private(set) var holdStart: TimeInterval?
    private(set) var lastShot: TimeInterval = -.infinity

    struct Output: Equatable {
        /// 0…1 hold progress (drives the shutter ring).
        var progress: Double
        /// True exactly once when the hold completes.
        var fire: Bool
    }

    mutating func update(isPerfect: Bool, enabled: Bool, now: TimeInterval) -> Output {
        guard enabled, isPerfect, now - lastShot >= cooldown else {
            holdStart = nil
            return Output(progress: 0, fire: false)
        }
        let start = holdStart ?? now
        holdStart = start
        let progress = min(1, max(0, (now - start) / holdDuration))
        if progress >= 1 {
            holdStart = nil
            lastShot = now
            return Output(progress: 1, fire: true)
        }
        return Output(progress: progress, fire: false)
    }

    /// Any shot (e.g. a manual shutter press) restarts the cooldown.
    mutating func noteShot(at time: TimeInterval) {
        lastShot = max(lastShot, time)
        holdStart = nil
    }

    mutating func reset() {
        holdStart = nil
    }
}
