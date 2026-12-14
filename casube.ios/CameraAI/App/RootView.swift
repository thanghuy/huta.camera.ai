import SwiftUI

/// Top-level router: shows one screen per `AppPhase` (onboarding → permission /
/// denied → camera) and crossfades between them. The phase is derived, never stored:
/// `AppPhase.resolve` reads whether onboarding was seen, the camera authorization, and
/// two in-session choices ("Để sau", "Xem lại giới thiệu"). The authorization is re-read
/// whenever the app becomes active, so granting access in Settings lands on the camera.
struct RootView: View {
    static let onboardingSeenKey = "cameraai.onboardingSeen"

    @State private var store = CameraStore()
    @AppStorage(AppLanguage.storageKey) private var language: AppLanguage = .system
    @AppStorage(RootView.onboardingSeenKey) private var onboardingSeen = false
    @State private var camera = CameraPermission.status
    @State private var permissionDeferred = false
    @State private var replayingIntro = false
    @State private var onboardingStartPage: OnboardingFlow.Page = .intro
    @Environment(\.scenePhase) private var scenePhase
    #if DEBUG
    /// `--phase` / `--camera` launch arguments; cleared by the first user action.
    @State private var forcedPhase: AppPhase?
    #endif

    private var phase: AppPhase {
        #if DEBUG
        if let forcedPhase { return forcedPhase }
        #endif
        return AppPhase.resolve(
            onboardingSeen: onboardingSeen,
            camera: camera,
            permissionDeferred: permissionDeferred,
            replayingIntro: replayingIntro
        )
    }

    var body: some View {
        ZStack {
            screen
                .transition(.opacity)
        }
        .animation(Motion.fade, value: phase)
        .environment(store)
        // In-app language: every localized Text re-resolves against this locale.
        .environment(\.locale, language.locale)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { camera = CameraPermission.status }
        }
        #if DEBUG
        .onAppear(perform: applyLaunchArguments)
        #endif
    }

    @ViewBuilder
    private var screen: some View {
        switch phase {
        case .onboarding:
            OnboardingFlow(startPage: onboardingStartPage, onFinish: finishOnboarding)
        case .permission:
            PermissionScreen(onAllow: requestCamera, onLater: deferPermission)
        case .denied:
            PermissionDeniedScreen(onOpenSettings: openSettings, onReplayIntro: replayIntro)
        case .camera:
            CameraScreen()
        }
    }

    // MARK: - Actions

    private func finishOnboarding() {
        userActed()
        onboardingSeen = true
        replayingIntro = false
        // A replayed intro shows the permission screen again if access is still undecided.
        permissionDeferred = false
        onboardingStartPage = .intro
    }

    private func requestCamera() {
        userActed()
        Task { @MainActor in
            _ = await CameraPermission.request()
            camera = CameraPermission.status
        }
    }

    private func deferPermission() {
        userActed()
        permissionDeferred = true
    }

    /// Settings shows no camera switch until the app has asked once, so an undecided
    /// status ("Để sau") gets the system prompt instead.
    private func openSettings() {
        userActed()
        if camera == .notDetermined {
            requestCamera()
        } else {
            CameraPermission.openSettings()
        }
    }

    private func replayIntro() {
        userActed()
        onboardingStartPage = .intro
        replayingIntro = true
    }

    private func userActed() {
        #if DEBUG
        forcedPhase = nil
        #endif
    }

    // MARK: - DEBUG launch arguments

    #if DEBUG
    /// - `--phase onboarding|permission|denied|camera` (`--camera` = `--phase camera`)
    /// - `--onboarding-page 1|2|3`
    /// - `--match-state none|far|close|perfect|lowlight` (same as the dev switch)
    /// - `--mode fullBody|halfBody|closeUp|couple|group`, `--ratio 4:3|16:9|1:1`
    /// - `--menu more|ratio`, `--grid`, `--perf`
    /// - `--auto on|off`, `--timer 0|3|10`: the AUTO pill and self-timer (persisted, like tapping them)
    /// - `--countdown auto|timer`: the countdown card, held on its first number (no capture)
    /// - `--review unsaved|saved`, `--save-error storage|auth`: the review screen with a
    ///   placeholder photo (and the save-error dialog)
    /// - `--lost`: the lost-subject sheet; `--people <n>`: the capture flow sees n people
    ///   (3+ in a single-person mode → the group toast after 1.5 s)
    /// - `--landscape [left|right]`: the camera laid out sideways whatever the phone does
    ///   (`left` by default: top of the phone on the left, as design 20)
    private func applyLaunchArguments() {
        let args = CommandLine.arguments
        func value(after flag: String) -> String? {
            guard let index = args.firstIndex(of: flag), args.indices.contains(index + 1) else { return nil }
            return args[index + 1]
        }
        if args.contains("--camera") { forcedPhase = .camera }
        if let raw = value(after: "--phase"), let phase = AppPhase(rawValue: raw) { forcedPhase = phase }
        if let raw = value(after: "--onboarding-page"), let number = Int(raw),
           let page = OnboardingFlow.Page(rawValue: number - 1) {
            onboardingStartPage = page
            forcedPhase = .onboarding
        }
        if let raw = value(after: "--match-state"), let state = MatchState(rawValue: raw) {
            store.manualMatchState = state
        }
        if let raw = value(after: "--mode"), let mode = ShotMode(rawValue: raw) { store.shotMode = mode }
        if let raw = value(after: "--ratio"), let ratio = AspectRatio(rawValue: raw) { store.aspectRatio = ratio }
        switch value(after: "--menu") {
        case "more": store.openMenu = .more
        case "ratio": store.openMenu = .aspectRatio
        default: break
        }
        if args.contains("--grid") { store.preferences.grid = true }
        if args.contains("--perf") { store.showsPerf = true }
        switch value(after: "--auto") {
        case "on": store.preferences.autoCapture = true
        case "off": store.preferences.autoCapture = false
        default: break
        }
        if let raw = value(after: "--timer"), let seconds = Int(raw), let timer = TimerOption(rawValue: seconds) {
            store.preferences.timer = timer
        }

        let countdown = value(after: "--countdown")
        switch countdown {
        case "auto":
            // AUTO arms on its own once the sample "perfect" has held for a moment.
            store.holdsCountdown = true
            store.manualMatchState = .perfect
            store.preferences.autoCapture = true
            store.preferences.timer = .off
        case "timer":
            store.holdsCountdown = true
            store.preferences.timer = .tenSeconds
            store.shutterTapped()
        default: break
        }

        let saveFailure: SaveFailure? = switch value(after: "--save-error") {
        case "storage": .storageFull
        case "auth": .notAuthorized
        default: nil
        }
        let review = value(after: "--review")
        let lost = args.contains("--lost")
        if let raw = value(after: "--people"), let count = Int(raw), count >= 0 {
            store.debugPersonCount = count
        }
        if lost { store.debugShowLost() }
        if args.contains("--landscape") {
            store.forcedOrientation = value(after: "--landscape") == "right" ? .landscapeRight : .landscapeLeft
        }
        // These all live on the camera screen.
        if countdown != nil || review != nil || saveFailure != nil || lost || store.debugPersonCount != nil
            || store.forcedOrientation != nil {
            forcedPhase = forcedPhase ?? .camera
        }
        if review != nil || saveFailure != nil {
            store.debugSaveFailure = saveFailure
            store.lastCapture = .sample(mode: store.shotMode, ratio: store.aspectRatio, isSaved: review == "saved")
            store.openGallery()
        }
    }
    #endif
}

#if DEBUG
#Preview {
    RootView()
}
#endif
