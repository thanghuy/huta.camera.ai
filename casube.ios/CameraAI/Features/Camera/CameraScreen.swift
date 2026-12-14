import SwiftUI
import UIKit

/// The camera (portrait): top bar, preview box with the guide frame, shot-mode strip,
/// shutter row. `RootView` shows it only with camera access.
///
/// GĐ 4: the shutter captures, crops to the ratio and saves straight away; AUTO capture,
/// the countdown and the review screen (where saving moves to) arrive in GĐ 5.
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
                lastPhoto: store.lastPhoto,
                onOpenGallery: nil,
                onShutter: capture,
                onFlip: { pipeline?.controller.flip() }
            )

            #if DEBUG
            MatchStateDevSwitch(manualState: $store.manualMatchState)
                .padding(.bottom, Spacing.s4)
            #endif
        }
        .background(AppColor.Surface.base.ignoresSafeArea())
        .overlay { menus }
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
        .onAppear(perform: startCamera)
        .onDisappear { pipeline?.stop() }
        // The camera pauses while the guide is replayed full screen.
        .onChange(of: store.isGuideReplayOpen) { _, isOpen in
            if isOpen { pipeline?.stop() } else { startCamera() }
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

    private func closeMenu() {
        withAnimation(Motion.fade) { store.openMenu = nil }
    }

    // MARK: - Camera

    private func startCamera() {
        let pipeline = self.pipeline ?? makePipeline()
        self.pipeline = pipeline
        pipeline.start()
    }

    private func makePipeline() -> CameraPipeline {
        let store = store
        let pipeline = CameraPipeline(mode: store.shotMode, ratio: store.aspectRatio)
        pipeline.onOutput = { store.apply($0) }
        pipeline.controller.onCapabilitiesChange = { store.apply($0) }
        pipeline.controller.setZoom(store.zoom)
        pipeline.controller.setFlash(store.preferences.flash)
        #if DEBUG
        pipeline.setMeasuresPerformance(store.showsPerf)
        pipeline.onPerf = { store.perfStats = $0 }
        #endif
        return pipeline
    }

    /// GĐ 4 interim: capture → crop → save to Photos. GĐ 5 replaces this with
    /// capture → review, saving only on "LƯU ẢNH".
    private func capture() {
        guard let pipeline else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let ratio = store.aspectRatio
        let store = store
        pipeline.controller.capturePhoto { image in
            guard let image else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                return
            }
            Task {
                let cropped = await Task.detached(priority: .userInitiated) {
                    PhotoSaver.crop(image, to: ratio)
                }.value
                store.lastPhoto = cropped
                do {
                    try await PhotoSaver.save(cropped)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                } catch {
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    CameraScreen()
        .environment(CameraStore())
}
#endif
