import SwiftUI
import UIKit
import QuartzCore
import Observation

/// Camera UI state shared by the camera screen and onboarding. Shot mode, aspect ratio
/// and the camera toggles persist across launches (UserDefaults).
///
/// It also runs the capture state machine (`CaptureFlow`): every match and a 10 Hz
/// heartbeat go in as events, and the effects come out as the countdown, the capture
/// request (`onCapture`, performed by the screen that owns the camera) and the review.
@Observable
final class CameraStore {
    private static let aspectRatioKey = "cameraai.aspectRatio"
    private static let shotModeKey = "cameraai.shotMode"
    private static let preferencesKey = "cameraai.preferences"
    /// How often the capture flow is fed while the camera is live (AUTO arming,
    /// countdown ticks, "nobody seen for 10 s").
    private static let heartbeatInterval: Duration = .milliseconds(100)

    // MARK: Persisted choices

    /// Picked in onboarding page 2 and the mode strip above the shutter.
    var shotMode: ShotMode {
        didSet {
            UserDefaults.standard.set(shotMode.rawValue, forKey: Self.shotModeKey)
            if shotMode != oldValue { send(.modeChanged(shotMode)) }
        }
    }
    var aspectRatio: AspectRatio {
        didSet { UserDefaults.standard.set(aspectRatio.rawValue, forKey: Self.aspectRatioKey) }
    }
    /// AUTO, timer, flash, grid, voice.
    var preferences: CameraPreferences {
        didSet {
            UserDefaults.standard.set(preferences.encoded(), forKey: Self.preferencesKey)
            if preferences.autoCapture != oldValue.autoCapture || preferences.timer != oldValue.timer {
                send(.settingsChanged(autoCapture: preferences.autoCapture, timer: preferences.timer))
            }
        }
    }

    // MARK: Camera

    var zoom: Zoom = .x1
    var capabilities = CameraCapabilities()
    var zoomOptions: [Zoom] {
        Zoom.options(isFrontCamera: capabilities.isFrontCamera, hasUltraWide: capabilities.hasUltraWide)
    }

    // MARK: Guidance (written by `CameraPipeline`)

    /// Smoothed matcher output for the current frame.
    var matchResult: MatchResult = .empty
    var isLowLight = false

    // MARK: Capture (effects of `CaptureFlow`)

    /// The running countdown: overlay on the preview, shutter becomes "stop".
    private(set) var countdown: CaptureFlow.Countdown?
    /// The number on the countdown overlay (total … 1).
    private(set) var countdownSecondsLeft = 0
    /// Requested by the flow; the lost sheet and group toast are drawn in GĐ 6.
    private(set) var isLostShown = false
    private(set) var suggestedGroupCount: Int?
    /// The last photo of this session: gallery thumbnail, review screen (Q6).
    var lastCapture: CapturedPhoto?
    var isReviewOpen = false

    /// Performs the `.capture` effect; set by the screen that owns the camera.
    @ObservationIgnored var onCapture: (() -> Void)?
    @ObservationIgnored private var flow: CaptureFlow
    @ObservationIgnored private var heartbeat: Task<Void, Never>?

    // MARK: Presentation

    var openMenu: CameraMenu?
    var isSettingsOpen = false {
        // A countdown must not capture behind a sheet.
        didSet { if isSettingsOpen { send(.cancelTapped) } }
    }
    var isGuideReplayOpen = false

    #if DEBUG
    /// Dev switch / `--match-state`: overrides the AI-driven result.
    var manualMatchState: MatchState?
    /// `--perf`: pipeline timings overlay.
    var showsPerf = false
    var perfStats = PerfStats()
    /// `--countdown`: the countdown stays on its first number and never captures.
    var holdsCountdown = false
    /// `--save-error`: the review screen opens showing this dialog.
    var debugSaveFailure: SaveFailure?
    #endif

    // MARK: Derived — what every match-driven view reads

    /// The match as displayed: low light replaces none/far/close (D5); in DEBUG the dev
    /// switch replaces everything with a sample result.
    var displayMatch: MatchResult {
        #if DEBUG
        if let manualMatchState { return manualMatchState.devSample }
        #endif
        var result = matchResult
        result.state = result.state.shown(isLowLight: isLowLight)
        return result
    }

    /// The single state every match-driven visual reads.
    var displayMatchState: MatchState { displayMatch.state }

    /// Status-pill hint (and, from GĐ 6, the spoken hint).
    var hint: SpokenText {
        displayMatchState.hint(direction: displayMatch.direction, autoCapture: preferences.autoCapture)
    }

    var isCountingDown: Bool { countdown != nil }

    /// The match the capture flow reacts to: the AI's, or the dev switch's sample.
    private var flowMatch: MatchResult {
        #if DEBUG
        if let manualMatchState { return manualMatchState.devSample }
        #endif
        return matchResult
    }

    init() {
        let defaults = UserDefaults.standard
        let shotMode = defaults.string(forKey: Self.shotModeKey).flatMap(ShotMode.init(rawValue:)) ?? .fullBody
        let preferences = CameraPreferences.decode(defaults.data(forKey: Self.preferencesKey))
        self.shotMode = shotMode
        self.preferences = preferences
        aspectRatio = defaults.string(forKey: Self.aspectRatioKey).flatMap(AspectRatio.init(rawValue:)) ?? .r4_3
        flow = CaptureFlow(mode: shotMode, autoCapture: preferences.autoCapture, timer: preferences.timer)
    }

    // MARK: Actions

    func toggleMenu(_ menu: CameraMenu) {
        openMenu = openMenu == menu ? nil : menu
    }

    func apply(_ output: CameraPipeline.Output) {
        if matchResult != output.match { matchResult = output.match }
        if isLowLight != output.isLowLight { isLowLight = output.isLowLight }
        send(.match(flowMatch, now: Self.now()))
    }

    func apply(_ capabilities: CameraCapabilities) {
        self.capabilities = capabilities
        zoom = zoom.available(in: zoomOptions)
    }

    // MARK: Capture flow

    /// The camera is live: feed the flow until `pauseCapture()`.
    func resumeCapture() {
        heartbeat?.cancel()
        heartbeat = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                self?.beat()
                try? await Task.sleep(for: Self.heartbeatInterval)
            }
        }
    }

    /// The camera stopped (review, guide replay, screen gone): no countdown may finish,
    /// and the last match is forgotten.
    func pauseCapture() {
        heartbeat?.cancel()
        heartbeat = nil
        send(.cancelTapped)
        matchResult = .empty
    }

    /// Shutter: capture now, start the timer, or (during a countdown) stop it.
    func shutterTapped() {
        send(.shutterTapped(now: Self.now()))
    }

    /// "HUỶ" on the countdown overlay.
    func cancelCountdown() {
        send(.cancelTapped)
    }

    /// The photo is cropped and in memory: show it for review.
    func captured(_ photo: CapturedPhoto) {
        lastCapture = photo
        send(.captured)
        isReviewOpen = true
    }

    func captureFailed() {
        send(.captureFailed)
    }

    /// Gallery button: reopen the last photo in the state it was left in (Q6).
    func openGallery() {
        guard lastCapture != nil else { return }
        send(.reviewOpened)
        if flow.phase == .reviewing { isReviewOpen = true }
    }

    /// The review screen is gone (closed, retake, "CHỤP TIẾP").
    func reviewClosed() {
        #if DEBUG
        debugSaveFailure = nil
        #endif
        send(.reviewClosed(now: Self.now()))
    }

    // MARK: - Flow plumbing

    private static func now() -> TimeInterval { CACurrentMediaTime() }

    private func beat() {
        let now = Self.now()
        if !isSettingsOpen, !isGuideReplayOpen, !isReviewOpen {
            send(.match(flowMatch, now: now))
        }
        guard let countdown else { return }
        #if DEBUG
        if holdsCountdown { return }
        #endif
        // Never show 0: the tick below captures at that moment.
        let secondsLeft = max(1, countdown.secondsLeft(at: now))
        if countdownSecondsLeft != secondsLeft { countdownSecondsLeft = secondsLeft }
        send(.tick(now: now))
    }

    private func send(_ event: CaptureFlow.Event) {
        for effect in flow.handle(event) {
            perform(effect)
        }
    }

    private func perform(_ effect: CaptureFlow.Effect) {
        switch effect {
        case .startCountdown(let countdown):
            countdownSecondsLeft = countdown.total
            self.countdown = countdown
        case .cancelCountdown:
            countdown = nil
        case .capture:
            countdown = nil
            if let onCapture {
                onCapture()
            } else {
                send(.captureFailed)
            }
        case .showLost:
            isLostShown = true
        case .hideLost:
            isLostShown = false
        case .showSuggestGroup(let personCount):
            suggestedGroupCount = personCount
        case .hideSuggestGroup:
            suggestedGroupCount = nil
        case .setAutoCapture(let isOn):
            preferences.autoCapture = isOn
        case .setMode(let mode):
            shotMode = mode
        }
    }
}
