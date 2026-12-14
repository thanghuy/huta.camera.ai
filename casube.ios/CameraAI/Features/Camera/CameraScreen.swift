import SwiftUI
import UIKit

/// The camera. Upright: top bar, preview box with the guide frame, shot-mode strip,
/// shutter row. Held sideways: `CameraLandscapeLayout`, turned upright on the screen,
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
            // The ratio menu has no button sideways; menus reopen where the layout puts them.
            store.openMenu = nil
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

    private var portrait: some View {
        @Bindable var store = store
        return VStack(spacing: 0) {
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
                onFlip: flipCamera
            )

            #if DEBUG
            MatchStateDevSwitch(manualState: $store.manualMatchState)
                .padding(.bottom, Spacing.s4)
            #endif
        }
        .overlay { menus(landscapeInsets: nil) }
        .overlay { lostSheet() }
    }

    /// The landscape layout drawn at the screen's height × width and turned upright. It
    /// ignores the safe area and gets it turned into its own coordinates instead.
    private var landscape: some View {
        GeometryReader { proxy in
            let orientation = store.orientation
            let insets = Self.landscapeInsets(from: proxy.safeAreaInsets, for: orientation)
            CameraLandscapeLayout(insets: insets, onFlip: flipCamera) {
                preview
            }
            .overlay { menus(landscapeInsets: insets) }
            .overlay { lostSheet(maxWidth: AppLayout.CameraLandscape.sheetMaxWidth) }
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

    private var preview: some View {
        @Bindable var store = store
        let match = store.displayMatch
        let guide = store.shotMode.guideFrame(for: store.aspectRatio, isLandscape: store.isLandscape).rect
        return ZStack {
            CameraPreview(
                layerView: previewLayerView,
                rotationAngle: store.orientation.captureRotationAngle,
                cameraRevision: store.cameraRevision
            )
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

    /// The open menu over a tap-catcher that closes it: under the top bar, or sideways
    /// (`landscapeInsets` given) beside the tool column.
    @ViewBuilder
    private func menus(landscapeInsets insets: EdgeInsets?) -> some View {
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
                    .padding(menuPadding(landscapeInsets: insets))
                }
                .transition(.opacity)
        }
    }

    private func menuPadding(landscapeInsets insets: EdgeInsets?) -> EdgeInsets {
        guard let insets else {
            let edge = AppLayout.Camera.menuEdge
            return EdgeInsets(top: Sizes.topBar, leading: edge, bottom: 0, trailing: edge)
        }
        return EdgeInsets(
            top: insets.top + AppLayout.CameraLandscape.menuTop,
            leading: insets.leading + AppLayout.CameraLandscape.toolColumn,
            bottom: 0,
            trailing: 0
        )
    }

    /// "Chưa thấy ai trong khung": scrim + bottom sheet over the whole camera. Sideways
    /// the sheet keeps to `maxWidth`, centered.
    private func lostSheet(maxWidth: CGFloat = .infinity) -> some View {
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
                .frame(maxWidth: maxWidth)
                .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .animation(frameAnimation, value: store.isLostShown)
    }

    private func closeMenu() {
        withAnimation(Motion.fade) { store.openMenu = nil }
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
