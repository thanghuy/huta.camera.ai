import Foundation
import QuartzCore
import os

/// Connects the camera to the guidance logic: every video frame feeds the light meter;
/// a throttled subset runs Vision → preview mapping → `FrameMatcher` → `MatchSmoother`.
/// All guidance state lives on the camera's video queue; results reach the UI through
/// `onOutput` on the main queue (only when something changed).
final class CameraPipeline {
    /// What the UI needs from one processed frame.
    struct Output: Equatable {
        var match: MatchResult
        var isLowLight: Bool
    }

    /// Settings the video queue reads on every frame.
    private struct Config {
        var mode: ShotMode
        var ratio: AspectRatio
        var measuresPerformance: Bool
        /// Bumped when the mode or ratio changes: the smoother starts over.
        var generation = 0
    }

    let controller = CameraController()

    /// Main queue.
    var onOutput: ((Output) -> Void)?
    /// Main queue, only while `measuresPerformance` is on.
    var onPerf: ((PerfStats) -> Void)?

    private let config: OSAllocatedUnfairLock<Config>
    // Video-queue state.
    private let detector = PoseDetector()
    private var smoother = MatchSmoother()
    private var lightMeter = LightMeter()
    private var perf = PerfStats()
    private var generation = 0
    private var lastOutput = Output(match: .empty, isLowLight: false)
    private var sawFirstFrame = false

    init(mode: ShotMode, ratio: AspectRatio, measuresPerformance: Bool = false) {
        config = OSAllocatedUnfairLock(initialState: Config(mode: mode, ratio: ratio, measuresPerformance: measuresPerformance))
        controller.onFrame = { [weak self] frame in self?.process(frame) }
        controller.onFrameDropped = { [weak self] in self?.perf.recordDroppedFrame() }
    }

    /// Starts (or restarts, after review) the camera; matching starts over so a stale
    /// "perfect" from before the pause can't linger.
    func start() {
        config.withLock { $0.generation += 1 }
        controller.start()
    }
    func stop() { controller.stop() }

    /// The shot mode or aspect ratio changed: match against the new guide frame.
    func configure(mode: ShotMode, ratio: AspectRatio) {
        config.withLock { config in
            guard config.mode != mode || config.ratio != ratio else { return }
            config.mode = mode
            config.ratio = ratio
            config.generation += 1
        }
    }

    func setMeasuresPerformance(_ enabled: Bool) {
        config.withLock { $0.measuresPerformance = enabled }
    }

    // MARK: - Video queue

    private func process(_ frame: CameraFrame) {
        let signposter = PipelineSignpost.signposter
        let frameInterval = signposter.beginInterval("frame")
        defer { signposter.endInterval("frame", frameInterval) }
        if !sawFirstFrame {
            sawFirstFrame = true
            signposter.emitEvent("first preview frame")
        }

        let config = self.config.withLock { $0 }
        let now = CACurrentMediaTime()
        var output = lastOutput
        // New mode / ratio, or a restart: start matching over and tell the UI so.
        var startsOver = false
        if config.generation != generation {
            generation = config.generation
            smoother.reset()
            output.match = .empty
            startsOver = true
        }
        output.isLowLight = lightMeter.feed(brightness: frame.brightness, now: now)

        let detectInterval = signposter.beginInterval("detect")
        let persons = detector.detectAll(in: frame.pixelBuffer, orientation: frame.orientation)
        signposter.endInterval("detect", detectInterval)
        if let persons {
            let matchInterval = signposter.beginInterval("map+match")
            // The front camera's buffer is already mirrored by its Vision orientation.
            let mapped = PreviewMapping(ratio: config.ratio).map(persons)
            let raw = FrameMatcher.match(persons: mapped, mode: config.mode, frame: config.mode.guideFrame(for: config.ratio))
            output.match = smoother.feed(raw, now: now)
            signposter.endInterval("map+match", matchInterval)
            if config.measuresPerformance {
                perf.record(milliseconds: (CACurrentMediaTime() - now) * 1000, now: now)
                let snapshot = perf
                DispatchQueue.main.async { self.onPerf?(snapshot) }
            }
        }

        guard startsOver || output != lastOutput else { return }
        lastOutput = output
        DispatchQueue.main.async { self.onOutput?(output) }
    }
}
