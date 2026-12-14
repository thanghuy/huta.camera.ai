import SwiftUI
import UIKit
import Observation

/// Camera UI state shared by the camera screen and onboarding. Shot mode, aspect ratio
/// and the camera toggles persist across launches (UserDefaults).
@Observable
final class CameraStore {
    private static let aspectRatioKey = "cameraai.aspectRatio"
    private static let shotModeKey = "cameraai.shotMode"
    private static let preferencesKey = "cameraai.preferences"

    // MARK: Persisted choices

    /// Picked in onboarding page 2 and the mode strip above the shutter.
    var shotMode: ShotMode {
        didSet { UserDefaults.standard.set(shotMode.rawValue, forKey: Self.shotModeKey) }
    }
    var aspectRatio: AspectRatio {
        didSet { UserDefaults.standard.set(aspectRatio.rawValue, forKey: Self.aspectRatioKey) }
    }
    /// AUTO, timer, flash, grid, voice.
    var preferences: CameraPreferences {
        didSet { UserDefaults.standard.set(preferences.encoded(), forKey: Self.preferencesKey) }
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

    // MARK: Presentation

    var openMenu: CameraMenu?
    var isSettingsOpen = false
    var isGuideReplayOpen = false
    /// Last photo taken in this session (gallery button thumbnail).
    var lastPhoto: UIImage?

    #if DEBUG
    /// Dev switch / `--match-state`: overrides the AI-driven result.
    var manualMatchState: MatchState?
    /// `--perf`: pipeline timings overlay.
    var showsPerf = false
    var perfStats = PerfStats()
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

    init() {
        let defaults = UserDefaults.standard
        shotMode = defaults.string(forKey: Self.shotModeKey).flatMap(ShotMode.init(rawValue:)) ?? .fullBody
        aspectRatio = defaults.string(forKey: Self.aspectRatioKey).flatMap(AspectRatio.init(rawValue:)) ?? .r4_3
        preferences = CameraPreferences.decode(defaults.data(forKey: Self.preferencesKey))
    }

    // MARK: Actions

    func toggleMenu(_ menu: CameraMenu) {
        openMenu = openMenu == menu ? nil : menu
    }

    func apply(_ output: CameraPipeline.Output) {
        if matchResult != output.match { matchResult = output.match }
        if isLowLight != output.isLowLight { isLowLight = output.isLowLight }
    }

    func apply(_ capabilities: CameraCapabilities) {
        self.capabilities = capabilities
        zoom = zoom.available(in: zoomOptions)
    }
}
