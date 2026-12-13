import Foundation
import CoreGraphics
import CoreVideo
import ImageIO

/// Tiny lock-protected box for values shared between the main actor and the
/// capture queues. NSLock keeps this independent of Swift-concurrency checking.
final class LockedValue<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Value

    init(_ value: Value) { self.value = value }

    func withLock<R>(_ body: (inout Value) throws -> R) rethrows -> R {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }

    var current: Value { withLock { $0 } }
}

/// The per-frame AI pipeline: Vision detection → map into viewfinder coords →
/// match vs reference → smooth → auto-capture hold timer → publish to main.
///
/// Threading:
/// - `update(config:)` / `noteShot()` are called on the MAIN actor. They only
///   write a lock-protected snapshot (`shared`).
/// - `process(...)` runs on the camera's VIDEO queue. It reads the snapshot
///   under the lock and owns `detector`, `smoother` and `timer` exclusively
///   (single-threaded use, never touched from main).
/// - Results hop to main via `Task { @MainActor in }` and are dropped if the
///   config changed in between (stale generation).
final class FramePipeline: @unchecked Sendable {
    /// Main-actor state the video queue needs, captured as a value snapshot.
    struct Config: Equatable {
        var mode: CameraMode = .nguoi
        /// Reference pose in viewfinder coords (already reduced for CHỤP CẬN).
        var reference: PoseSnapshot = .standing()
        /// Portrait width/height of the viewfinder box (`AspectRatio.previewRatio`).
        var boxAspect: CGFloat = 3.0 / 4.0
        var isFront = false
        var autoCaptureEnabled = true

        /// Fields whose change invalidates smoothing history.
        fileprivate func sameScene(as other: Config) -> Bool {
            mode == other.mode && reference == other.reference
                && boxAspect == other.boxAspect && isFront == other.isFront
        }
    }

    struct Output {
        /// Live skeleton in viewfinder coords (nil when nobody is visible).
        let livePose: PoseSnapshot?
        /// Smoothed match result.
        let result: PoseMatchResult
        let autoCaptureProgress: Double
        let autoCaptureFire: Bool
        fileprivate let generation: Int
    }

    private struct Shared {
        var config: Config?
        /// Bumped whenever the scene changes → smoother/timer reset, stale outputs dropped.
        var generation = 0
        /// Uptime of the last shot (manual or auto) — restarts the auto-capture cooldown.
        var lastShotAt: TimeInterval = -.infinity
    }

    private let shared = LockedValue(Shared())

    // VIDEO-QUEUE-ONLY state.
    private let detector = PoseDetector()
    private var smoother = MatchSmoother()
    private var timer = AutoCaptureTimer()
    private var seenGeneration = -1

    /// Called on the main actor with each processed frame. Set it on main
    /// before the camera starts.
    var onOutput: (@MainActor (Output) -> Void)?

    // MARK: Main-actor side

    func update(config: Config) {
        shared.withLock { s in
            if let old = s.config, old.sameScene(as: config) {
                s.config = config
            } else {
                s.config = config
                s.generation += 1
            }
        }
    }

    func noteShot() {
        let now = ProcessInfo.processInfo.systemUptime
        shared.withLock { $0.lastShotAt = now }
    }

    /// Stops publishing until the next `update(config:)` (e.g. screen hidden).
    func suspend() {
        shared.withLock { s in
            s.config = nil
            s.generation += 1
        }
    }

    private func isCurrent(_ generation: Int) -> Bool {
        shared.withLock { $0.generation == generation && $0.config != nil }
    }

    // MARK: Video-queue side

    /// - Parameters:
    ///   - orientation: how Vision must orient the buffer to make it upright.
    ///   - mirrored: true when the buffer is NOT mirrored but the preview is
    ///     (front camera), so the mapped pose has to be flipped to line up.
    func process(_ pixelBuffer: CVPixelBuffer, orientation: CGImagePropertyOrientation, mirrored: Bool) {
        let snapshot = shared.withLock { s in (s.config, s.generation, s.lastShotAt) }
        guard let config = snapshot.0 else { return }
        let generation = snapshot.1

        if generation != seenGeneration {
            seenGeneration = generation
            smoother.reset()
            timer.reset()
        }
        if snapshot.2 > timer.lastShot {
            timer.noteShot(at: snapshot.2)
        }

        // Group mode is UI-only (no real multi-person scoring yet).
        guard config.mode != .nhom else { return }
        guard let raw = detector.detect(in: pixelBuffer, orientation: orientation) else { return }

        let bufferAspect = FrameMapping.orientedAspect(
            width: CVPixelBufferGetWidth(pixelBuffer),
            height: CVPixelBufferGetHeight(pixelBuffer),
            orientation: orientation
        )
        let live = FrameMapping.map(raw, bufferAspect: bufferAspect, boxAspect: config.boxAspect, mirrored: mirrored)

        let result = smoother.update(PoseMatcher.match(live: live, reference: config.reference))
        let auto = timer.update(
            isPerfect: result.state == .perfect,
            enabled: config.autoCaptureEnabled,
            now: ProcessInfo.processInfo.systemUptime
        )

        let output = Output(
            livePose: live.points.isEmpty ? nil : live,
            result: result,
            autoCaptureProgress: auto.progress,
            autoCaptureFire: auto.fire,
            generation: generation
        )
        Task { @MainActor [weak self] in
            guard let self, self.isCurrent(output.generation) else { return }
            self.onOutput?(output)
        }
    }
}
