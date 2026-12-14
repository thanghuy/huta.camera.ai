import SwiftUI
import UIKit

/// The camera (portrait): top bar, preview box with the guide frame, shot-mode strip,
/// shutter row. `RootView` shows it only with camera access.
///
/// The store's `CaptureFlow` decides when to capture (shutter, timer, AUTO countdown);
/// this screen owns the camera, performs the capture (crop to the ratio, in memory) and
/// presents the review screen, pausing the camera while it is up.
struct CameraScreen: View {
    @Environment(CameraStore.self) private var store
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pipeline: CameraPipeline?

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            CameraTopBar()

            Viewfinder(aspectRatio: store.aspectRatio) {
                preview
            }
            .animation(frameAnimation, value: store.aspectRatio)

            ModeCarousel(selection: $store.shotMode)
                .padding(.horizontal, AppLayout.Camera.modeStripHorizontal)
                .padding(.top, AppLayout.Camera.modeStripTop)
                .padding(.bottom, AppLayout.Camera.modeStripBottom)

            ShutterRow(
                state: store.displayMatchState,
                isCountingDown: store.isCountingDown,
                lastPhoto: store.lastCapture?.image,
                onOpenGallery: store.isCountingDown ? nil : { store.openGallery() },
                onShutter: { store.shutterTapped() },
                onFlip: { pipeline?.controller.flip() }
            )

            #if DEBUG
            MatchStateDevSwitch(manualState: $store.manualMatchState)
                .padding(.bottom, Spacing.s4)
            #endif
        }
        .background(AppColor.Surface.base.ignoresSafeArea())
        .overlay { menus }
        .overlay { lostSheet }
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
        .onAppear(perform: startCamera)
        .onDisappear(perform: pauseCamera)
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
        .onChange(of: store.zoom) { _, zoom in pipeline?.controller.setZoom(zoom) }
        .onChange(of: store.preferences.flash) { _, isOn in pipeline?.controller.setFlash(isOn) }
        .onChange(of: store.shotMode) { _, mode in pipeline?.configure(mode: mode, ratio: store.aspectRatio) }
        .onChange(of: store.aspectRatio) { _, ratio in pipeline?.configure(mode: store.shotMode, ratio: ratio) }
        #if DEBUG
        // `--perf` may be applied after the pipeline was created.
        .onChange(of: store.showsPerf) { _, isOn in pipeline?.setMeasuresPerformance(isOn) }
        #endif
    }

    // MARK: - Preview

    private var frameAnimation: Animation {
        Motion.resolve(Motion.frame, reduceMotion: reduceMotion)
    }

    private var preview: some View {
        @Bindable var store = store
        let match = store.displayMatch
        let guide = store.shotMode.guideFrame(for: store.aspectRatio).rect
        return ZStack {
            if let pipeline {
                CameraPreview(session: pipeline.controller.session)
            }
            GuideMask(frame: guide)
            if store.preferences.grid {
                GridOverlay()
            }
            GuideFrameOverlay(frame: guide, state: match.state, direction: match.direction)
        }
        .animation(frameAnimation, value: guide)
        .animation(Motion.fade, value: match.state)
        .overlay {
            if let countdown = store.countdown {
                CountdownOverlay(
                    kind: countdown.kind,
                    secondsLeft: store.countdownSecondsLeft,
                    onCancel: { store.cancelCountdown() }
                )
                .transition(.opacity)
            }
        }
        .animation(Motion.fade, value: store.isCountingDown)
        .overlay(alignment: .bottom) {
            if let personCount = store.suggestedGroupCount {
                SuggestGroupToast(
                    personCount: personCount,
                    onAccept: { store.acceptGroupSuggestion() },
                    onDismiss: { store.dismissGroupSuggestion() }
                )
                .padding(.horizontal, AppLayout.Camera.zoomInset)
                .padding(.bottom, AppLayout.Camera.toastBottom)
                .transition(.opacity)
            }
        }
        .animation(Motion.fade, value: store.suggestedGroupCount)
        .overlay(alignment: .top) {
            StatusPill(
                state: match.state,
                percent: match.percent,
                direction: match.direction,
                hint: store.hint.text
            )
            .padding(.top, AppLayout.Camera.statusPillTop)
            .animation(Motion.fade, value: match.state)
        }
        .overlay(alignment: .bottomLeading) {
            ZoomPill(options: store.zoomOptions, selection: $store.zoom)
                .padding(AppLayout.Camera.zoomInset)
        }
        #if DEBUG
        .overlay(alignment: .topLeading) {
            if store.showsPerf {
                PerfOverlay(stats: store.perfStats)
                    .padding(AppLayout.Camera.zoomInset)
            }
        }
        #endif
    }

    // MARK: - Menus

    /// The open menu under the top bar, over a tap-catcher that closes it.
    @ViewBuilder
    private var menus: some View {
        if let menu = store.openMenu {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { closeMenu() }
                .accessibilityAction(.escape) { closeMenu() }
                .overlay(alignment: menu == .more ? .topLeading : .topTrailing) {
                    Group {
                        switch menu {
                        case .more: MoreMenu()
                        case .aspectRatio: AspectRatioMenu()
                        }
                    }
                    .padding(.top, Sizes.topBar)
                    .padding(.horizontal, AppLayout.Camera.menuEdge)
                }
                .transition(.opacity)
        }
    }

    /// "Chưa thấy ai trong khung": scrim + bottom sheet over the whole camera.
    private var lostSheet: some View {
        ZStack(alignment: .bottom) {
            if store.isLostShown {
                AppColor.Overlay.scrim
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                    .transition(.opacity)
                LostSheet(
                    onManual: { store.lostManual() },
                    onRetry: { store.lostRetry() }
                )
                .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .animation(frameAnimation, value: store.isLostShown)
    }

    private func closeMenu() {
        withAnimation(Motion.fade) { store.openMenu = nil }
    }

    // MARK: - Camera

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
        pipeline.onOutput = { store.apply($0) }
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
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let match = store.displayMatch
        let mode = store.shotMode
        let ratio = store.aspectRatio
        pipeline.controller.capturePhoto { image in
            guard let image else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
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
