import SwiftUI
import UIKit

/// The camera. Upright: top bar, preview with the guide frame, shot-mode strip,
/// shutter row, the preview running edge to edge. Held sideways: `CameraLandscapeLayout`, turned upright on the screen,
/// which stays portrait (D10). `RootView` shows it only with camera access.
///
/// The store's `CaptureFlow` decides when to capture (shutter, timer, AUTO countdown);
/// this screen owns the camera, performs the capture (crop to the ratio, in memory) and
/// presents the review screen, pausing the camera while it is up. Review, settings and
/// the guide replay stay portrait.
struct CameraScreen: View {
    @Environment(CameraStore.self) private var store
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pipeline: CameraPipeline?
    /// The one preview layer, handed between the portrait and landscape boxes.
    @State private var previewLayerView = CameraPreview.LayerView()
    /// Height of the bottom controls, which may lie over the preview.
    @State private var controlsHeight: CGFloat = 0

    var body: some View {
        @Bindable var store = store
        ZStack {
            if store.isLandscape {
                landscape
                    .transition(.opacity)
            } else {
                portrait
                    .transition(.opacity)
            }
        }
        .animation(Motion.fade, value: store.isLandscape)
        .background(AppColor.Surface.base.ignoresSafeArea())
        .statusBarHidden(store.isLandscape)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $store.isSettingsOpen) {
            SettingsSheet()
                .environment(\.locale, locale)
        }
        .fullScreenCover(isPresented: $store.isGuideReplayOpen) {
            OnboardingFlow { store.isGuideReplayOpen = false }
                .environment(store)
                .environment(\.locale, locale)
        }
        .fullScreenCover(isPresented: $store.isReviewOpen) {
            if let photo = Binding($store.lastCapture) {
                ReviewScreen(photo: photo, failure: initialSaveFailure) {
                    store.isReviewOpen = false
                }
                .environment(\.locale, locale)
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: store.captureCount)
        .sensoryFeedback(.error, trigger: store.captureFailureCount)
        .onAppear(perform: startCamera)
        .onDisappear(perform: pauseCamera)
        .task { await followDeviceOrientation() }
        // The camera pauses while the guide is replayed or a photo is reviewed full screen.
        .onChange(of: store.isGuideReplayOpen) { _, isOpen in
            if isOpen { pauseCamera() } else { startCamera() }
        }
        .onChange(of: store.isReviewOpen) { _, isOpen in
            if isOpen {
                pauseCamera()
            } else {
                store.reviewClosed()
                startCamera()
            }
        }
        .onChange(of: store.orientation) { _, orientation in
            // The "…" sheet only lives in the landscape layout.
            if !orientation.isLandscape { store.isMoreSheetOpen = false }
            pipeline?.setOrientation(orientation)
        }
        .onChange(of: store.zoom) { _, zoom in pipeline?.controller.setZoom(zoom) }
        .onChange(of: store.preferences.flash) { _, isOn in pipeline?.controller.setFlash(isOn) }
        .onChange(of: store.shotMode) { _, mode in pipeline?.configure(mode: mode, ratio: store.aspectRatio) }
        .onChange(of: store.aspectRatio) { _, ratio in pipeline?.configure(mode: store.shotMode, ratio: ratio) }
        #if DEBUG
        // `--perf` may be applied after the pipeline was created.
        .onChange(of: store.showsPerf) { _, isOn in pipeline?.setMeasuresPerformance(isOn) }
        #endif
    }

    // MARK: - Layouts

    /// The preview reaches both screen edges (`CameraLayout`); the top bar and the bottom
    /// controls sit around it, or over it when the ratio is taller than the room left.
    private var portrait: some View {
        @Bindable var store = store
        return GeometryReader { proxy in
            let container = proxy.size
            let box = CameraLayout.previewFrame(in: container, topBar: Sizes.topBar, ratio: store.aspectRatio)
            let covered = CameraLayout.bottomOverlap(preview: box, container: container, controlsHeight: controlsHeight)
            ZStack(alignment: .top) {
                preview(topCovered: max(0, Sizes.topBar - box.minY), bottomCovered: covered)
                    .frame(width: box.width, height: box.height)
                    .background(AppColor.Surface.preview)
                    .clipped()
                    .offset(y: box.minY)
                    .frame(width: container.width, height: container.height, alignment: .top)

                CameraTopBar()

                bottomControls
                    .background(covered > 0 ? AppColor.Overlay.controls : Color.clear)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { controlsHeight = $0 }
                    .frame(width: container.width, height: container.height, alignment: .bottom)
            }
            .animation(frameAnimation, value: store.aspectRatio)
        }
        .background(AppColor.Surface.viewfinder.ignoresSafeArea())
    }

    private var bottomControls: some View {
        @Bindable var store = store
        return VStack(spacing: 0) {
            // Edge to edge: the strip scrolls and centers the selected mode.
            ModeStrip(selection: $store.shotMode, isLocked: store.isModeLocked)
                .padding(.top, AppLayout.Camera.modeStripTop)
                .padding(.bottom, AppLayout.Camera.modeStripBottom)

            ShutterRow(
                state: store.displayMatchState,
                isCountingDown: store.isCountingDown,
                lastPhoto: store.lastCapture?.image,
                onOpenGallery: store.isCountingDown ? nil : { store.openGallery() },
                onShutter: { store.shutterTapped() },
                onFlip: flipCamera
            )

            #if DEBUG
            if store.manualMatchState != nil {
                MatchStateDevSwitch(manualState: $store.manualMatchState)
                    .padding(.bottom, Spacing.s4)
            }
            #endif
        }
    }

    /// The landscape layout drawn at the screen's height × width and turned upright. It
    /// ignores the safe area and gets it turned into its own coordinates instead.
    private var landscape: some View {
        GeometryReader { proxy in
            let orientation = store.orientation
            let insets = Self.landscapeInsets(from: proxy.safeAreaInsets, for: orientation)
            CameraLandscapeLayout(insets: insets, onFlip: flipCamera) {
                preview()
            }
            .overlay { moreSheet }
            .frame(width: proxy.size.height, height: proxy.size.width)
            .ignoresSafeArea()
            .rotationEffect(.degrees(orientation.layoutRotationDegrees))
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }

    /// The screen's safe area seen from the turned layout. Turned clockwise
    /// (`landscapeLeft`) the screen's top becomes the layout's left; the other way, its
    /// bottom. The screen ends keep at least the design's 20.
    private static func landscapeInsets(from safe: EdgeInsets, for orientation: DeviceOrientation) -> EdgeInsets {
        let turned = orientation == .landscapeRight
            ? EdgeInsets(top: safe.leading, leading: safe.bottom, bottom: safe.trailing, trailing: safe.top)
            : EdgeInsets(top: safe.trailing, leading: safe.top, bottom: safe.leading, trailing: safe.bottom)
        let minimum = AppLayout.CameraLandscape.minimumInset
        return EdgeInsets(
            top: turned.top,
            leading: max(turned.leading, minimum),
            bottom: turned.bottom,
            trailing: max(turned.trailing, minimum)
        )
    }

    // MARK: - Preview

    private var frameAnimation: Animation {
        Motion.resolve(Motion.frame, reduceMotion: reduceMotion)
    }

    /// The picture and everything drawn on it. `topCovered` / `bottomCovered`: how much of
    /// its edges lies under the controls, so the pills stay in the clear.
    private func preview(topCovered: CGFloat = 0, bottomCovered: CGFloat = 0) -> some View {
        @Bindable var store = store
        let match = store.displayMatch
        let isGuided = store.shotMode.isGuided
        let guide = store.shotMode.guideFrame(for: store.aspectRatio, isLandscape: store.isLandscape).rect
        return ZStack {
            CameraPreview(
                layerView: previewLayerView,
                rotationAngle: store.previewRotationAngle,
                cameraRevision: store.cameraRevision
            )
            // Dim only once someone is there: with nobody the screen is a plain camera.
            if isGuided, match.personCount > 0 {
                GuideMask(frame: guide)
                    .transition(.opacity)
            }
            if store.preferences.grid {
                GridOverlay()
            }
            if isGuided {
                PeopleOutline(people: match.people)
                GuideFrameOverlay(frame: guide, state: match.state, direction: match.direction)
            }
        }
        .animation(frameAnimation, value: guide)
        .animation(Motion.fade, value: match.state)
        .animation(Motion.fade, value: match.personCount > 0)
        .overlay(alignment: .top) {
            if store.showsStatus {
                StatusPill(
                    state: match.state,
                    percent: match.percent,
                    direction: match.direction,
                    hint: store.hint.text
                )
                .padding(.top, AppLayout.Camera.statusPillTop + topCovered)
                .transition(.opacity)
            }
        }
        .animation(Motion.fade, value: store.showsStatus)
        .overlay(alignment: .bottom) {
            VStack(spacing: Spacing.s8) {
                if let personCount = store.suggestedGroupCount {
                    SuggestGroupToast(
                        personCount: personCount,
                        onAccept: { store.acceptGroupSuggestion() },
                        onDismiss: { store.dismissGroupSuggestion() }
                    )
                    .transition(.opacity)
                }
                // Zoom is of no use while counting down: its slot shows the countdown, below
                // the guide frame, so the person holding still stays in view.
                if let countdown = store.countdown {
                    CountdownOverlay(
                        kind: countdown.kind,
                        secondsLeft: store.countdownSecondsLeft,
                        onCancel: { store.cancelCountdown() }
                    )
                    .transition(.opacity)
                } else {
                    ZoomPill(options: store.zoomOptions, selection: $store.zoom)
                        .transition(.opacity)
                }
            }
            .animation(Motion.fade, value: store.isCountingDown)
            .padding(.horizontal, AppLayout.Camera.zoomInset)
            .padding(.bottom, AppLayout.Camera.zoomInset + bottomCovered)
        }
        .animation(Motion.fade, value: store.suggestedGroupCount)
        #if DEBUG
        .overlay(alignment: .topLeading) {
            if store.showsPerf {
                PerfOverlay(stats: store.perfStats)
                    .padding(AppLayout.Camera.zoomInset)
                    .padding(.top, topCovered)
            }
        }
        #endif
    }

    // MARK: - Sheets

    /// "…" options sideways: scrim (tap to close) + bottom sheet inside the turned layout.
    /// Upright the "…" button is a system `Menu` (`MoreMenu`).
    private var moreSheet: some View {
        ZStack(alignment: .bottom) {
            if store.isMoreSheetOpen {
                AppColor.Overlay.scrim
                    .ignoresSafeArea()
                    .onTapGesture { store.isMoreSheetOpen = false }
                    .accessibilityHidden(true)
                    .transition(.opacity)
                MoreSheet()
                    .frame(maxWidth: AppLayout.CameraLandscape.sheetMaxWidth)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .animation(frameAnimation, value: store.isMoreSheetOpen)
    }

    // MARK: - Camera

    private func flipCamera() {
        pipeline?.controller.flip()
    }

    /// Follows how the phone is held while the camera is on screen. Lying flat or upside
    /// down keeps the last orientation (`DeviceOrientation.resolve`).
    private func followDeviceOrientation() async {
        let device = UIDevice.current
        device.beginGeneratingDeviceOrientationNotifications()
        defer { device.endGeneratingDeviceOrientationNotifications() }
        updateDeviceOrientation()
        for await _ in NotificationCenter.default.notifications(named: UIDevice.orientationDidChangeNotification) {
            updateDeviceOrientation()
        }
    }

    private func updateDeviceOrientation() {
        let next = DeviceOrientation.resolve(
            rawValue: UIDevice.current.orientation.rawValue,
            current: store.deviceOrientation
        )
        if next != store.deviceOrientation { store.deviceOrientation = next }
    }

    private func startCamera() {
        let pipeline = self.pipeline ?? makePipeline()
        self.pipeline = pipeline
        pipeline.start()
        store.resumeCapture()
    }

    private func pauseCamera() {
        pipeline?.stop()
        store.pauseCapture()
    }

    private func makePipeline() -> CameraPipeline {
        let store = store
        let pipeline = CameraPipeline(mode: store.shotMode, ratio: store.aspectRatio)
        previewLayerView.previewLayer.session = pipeline.controller.session
        pipeline.setOrientation(store.orientation)
        pipeline.onOutput = { store.apply($0) }
        pipeline.controller.previewLayer = previewLayerView.previewLayer
        pipeline.controller.onCapabilitiesChange = { store.apply($0) }
        pipeline.controller.setZoom(store.zoom)
        pipeline.controller.setFlash(store.preferences.flash)
        store.onCapture = { [weak pipeline, weak store] in
            guard let pipeline, let store else { return }
            Self.capture(with: pipeline, store: store)
        }
        #if DEBUG
        pipeline.setMeasuresPerformance(store.showsPerf)
        pipeline.onPerf = { store.perfStats = $0 }
        #endif
        return pipeline
    }

    /// The `.capture` effect: take the photo, crop it to the ratio in memory and hand it
    /// to the store, which opens the review. Nothing is saved here (D2).
    private static func capture(with pipeline: CameraPipeline, store: CameraStore) {
        let match = store.displayMatch
        let mode = store.shotMode
        let ratio = store.aspectRatio
        pipeline.controller.capturePhoto { image in
            guard let image else {
                store.captureFailed()
                return
            }
            Task { @MainActor in
                let cropped = await Task.detached(priority: .userInitiated) {
                    PhotoSaver.crop(image, to: ratio)
                }.value
                store.captured(CapturedPhoto(
                    image: cropped,
                    mode: mode,
                    ratio: ratio,
                    matchState: match.state,
                    percent: match.percent
                ))
            }
        }
    }

    /// `--save-error` opens the review with its dialog showing.
    private var initialSaveFailure: SaveFailure? {
        #if DEBUG
        return store.debugSaveFailure
        #else
        return nil
        #endif
    }
}

#if DEBUG
#Preview {
    CameraScreen()
        .environment(CameraStore())
}
#endif
