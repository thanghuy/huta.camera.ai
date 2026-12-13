import SwiftUI
import UIKit

/// Frame 04 — live pose camera: permission gate, viewfinder + AI overlay,
/// zoom/aspect/mode controls, pose library, shutter (manual + auto) → crop → save.
struct CameraScreen: View {
    @Environment(CameraStore.self) private var store

    private enum Permission {
        case checking, granted, denied
    }

    @State private var permission: Permission = .checking
    @State private var controller = CameraController()
    @State private var pipeline = FramePipeline()
    @State private var isFront = false
    @State private var isCapturing = false
    @State private var shotFlash = false
    /// Thumbnail of the last saved (cropped) photo for the photo button.
    @State private var lastPhoto: UIImage?
    @State private var toast: CameraToast?
    @State private var toastDismissTask: Task<Void, Never>?

    var body: some View {
        @Bindable var store = store
        ZStack {
            Tokens.cameraBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                CameraTopBar(
                    flashMode: $store.flashMode,
                    isGridVisible: $store.isGridVisible,
                    autoCaptureEnabled: $store.autoCaptureEnabled,
                    aspectRatio: $store.aspectRatio,
                    isAspectMenuOpen: $store.isAspectMenuOpen
                )

                Viewfinder(
                    state: store.displayMatchState,
                    mode: store.mode,
                    aspectRatio: store.aspectRatio
                ) {
                    viewfinderContent
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(12)

                ZoomSelector(zoom: $store.zoom)
                    .padding(.bottom, 14)

                actionRow
                    .padding(.top, 4)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 12)

                ModeSelector(
                    mode: $store.mode,
                    openLibrary: { store.isPoseLibraryOpen = true },
                    onUnavailable: { _ in showToast(.groupComingSoon) }
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

                #if DEBUG
                MatchStateDevSwitch(manualState: $store.manualMatchState)
                    .padding(.bottom, 6)
                #endif
            }

            if let toast {
                SavedToast(toast: toast)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 220)
            }
        }
        .preferredColorScheme(.dark)
        // Tap-outside closes the aspect popup; keyed as overlay so it sits above all chrome.
        .overlay {
            if store.isAspectMenuOpen {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.15)) { store.isAspectMenuOpen = false }
                    }
                    .overlay(alignment: .topTrailing) {
                        AspectRatioMenu(aspectRatio: $store.aspectRatio, isMenuOpen: $store.isAspectMenuOpen)
                            .padding(.top, 40)
                            .padding(.trailing, 22)
                    }
            }
        }
        .sheet(isPresented: $store.isPoseLibraryOpen) {
            PoseLibrarySheet().environment(store)
        }
        .task { await startCamera() }
        .onDisappear {
            pipeline.suspend()
            controller.stop()
            clearLiveState()
        }
        .onChange(of: store.zoom) { _, newZoom in
            controller.setZoom(newZoom)
        }
        // Main-actor state → lock-protected snapshot read by the video queue.
        .onChange(of: pipelineConfig) { _, config in
            pipeline.update(config: config)
        }
        .onChange(of: store.mode) { _, newMode in
            if newMode == .nhom { clearLiveState() }
        }
        .onChange(of: store.autoCaptureEnabled) { _, enabled in
            if !enabled { store.autoCaptureProgress = 0 }
        }
        .onChange(of: store.autoCaptureRequest) { _, _ in
            capturePhoto(isAuto: true)
        }
        .animation(.easeInOut(duration: 0.18), value: toast)
    }

    // MARK: - Sections

    @ViewBuilder
    private var viewfinderContent: some View {
        switch permission {
        case .granted:
            ZStack {
                CameraPreview(session: controller.session)
                // Brief dim as shutter feedback (also signals an auto-capture).
                Color.black
                    .opacity(shotFlash ? 0.55 : 0)
                    .allowsHitTesting(false)
            }
        case .checking:
            Tokens.viewfinderInner
        case .denied:
            VStack(spacing: 12) {
                Image(systemName: "video.slash")
                    .font(.system(size: 28))
                    .foregroundStyle(Tokens.muted)
                Text("Camera.AI cần quyền truy cập camera")
                    .font(AppFont.medium(14))
                    .foregroundStyle(.white)
                Text("Vào Cài đặt để cấp quyền camera cho ứng dụng.")
                    .font(AppFont.regular(12))
                    .foregroundStyle(Tokens.muted)
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Mở Cài đặt")
                        .font(AppFont.medium(13))
                        .foregroundStyle(Tokens.ink)
                        .padding(.vertical, 9)
                        .padding(.horizontal, 18)
                        .background(Tokens.yellow, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .multilineTextAlignment(.center)
            .padding(24)
        }
    }

    private var actionRow: some View {
        HStack {
            Button {
                openPhotosApp()
            } label: {
                ZStack(alignment: .bottomTrailing) {
                    if let lastPhoto {
                        Image(uiImage: lastPhoto)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Tokens.photoButtonGradient)
                        Image(systemName: "photo")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Tokens.yellow)
                            .padding(6)
                    }
                }
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mở ứng dụng Ảnh")

            Spacer()

            ShutterButton(state: store.displayMatchState, progress: store.autoCaptureProgress) {
                capturePhoto(isAuto: false)
            }

            Spacer()

            Button {
                isFront.toggle()
                controller.setPosition(isFront ? .front : .back)
                store.livePose = nil
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Tokens.glassGradient, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Đổi camera")
        }
    }

    // MARK: - Camera / AI pipeline

    /// Value snapshot of everything the video queue needs from main-actor state.
    private var pipelineConfig: FramePipeline.Config {
        let reference = store.selectedPose?.keypoints ?? .standing()
        return FramePipeline.Config(
            mode: store.mode,
            reference: store.mode == .can ? reference.upperBody : reference,
            boxAspect: store.aspectRatio.previewRatio,
            isFront: isFront,
            autoCaptureEnabled: store.autoCaptureEnabled
        )
    }

    private func startCamera() async {
        let granted = await CameraController.requestPermission()
        permission = granted ? .granted : .denied
        guard granted else { return }

        // Results arrive on the main actor; only the store is touched here.
        let store = store
        pipeline.onOutput = { output in
            store.livePose = output.livePose
            store.matchResult = output.result
            store.matchState = output.result.state
            if store.autoCaptureProgress != output.autoCaptureProgress {
                store.autoCaptureProgress = output.autoCaptureProgress
            }
            if output.autoCaptureFire {
                store.autoCaptureRequest += 1
            }
        }
        // Method reference (not a closure formed here) so nothing main-actor
        // isolated is invoked from the video queue. Set once: the video queue
        // may still be delivering frames when the view re-appears.
        if controller.onFrame == nil {
            controller.onFrame = pipeline.process(_:orientation:mirrored:)
        }
        pipeline.update(config: pipelineConfig)
        controller.setPosition(isFront ? .front : .back)
        controller.start()
        controller.setZoom(store.zoom)
    }

    private func clearLiveState() {
        store.livePose = nil
        store.matchResult = nil
        store.matchState = .none
        store.autoCaptureProgress = 0
    }

    /// Shared by the shutter button and auto-capture.
    private func capturePhoto(isAuto: Bool) {
        guard permission == .granted, !isCapturing else { return }
        if isAuto {
            // The toggle may have been switched off while the request was in flight.
            guard store.autoCaptureEnabled, store.mode != .nhom else { return }
        }
        isCapturing = true
        pipeline.noteShot()
        store.autoCaptureProgress = 0
        UIImpactFeedbackGenerator(style: isAuto ? .light : .medium).impactOccurred()
        flashViewfinder()

        let ratio = store.aspectRatio
        controller.capturePhoto(flash: store.flashMode) { image in
            isCapturing = false
            guard let image else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                showToast(.saveFailed)
                return
            }
            Task {
                do {
                    let thumbnail = try await PhotoSaver.save(image, croppedTo: ratio)
                    lastPhoto = thumbnail
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    showToast(.saved)
                } catch {
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                    showToast(.saveFailed)
                }
            }
        }
    }

    private func flashViewfinder() {
        shotFlash = true
        Task {
            try? await Task.sleep(for: .milliseconds(70))
            withAnimation(.easeOut(duration: 0.25)) { shotFlash = false }
        }
    }

    /// Opens the system Photos app (no photo-library read permission needed).
    private func openPhotosApp() {
        guard let url = URL(string: "photos-redirect://") else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    private func showToast(_ newToast: CameraToast) {
        toastDismissTask?.cancel()
        toast = newToast
        toastDismissTask = Task {
            try? await Task.sleep(for: .seconds(1.6))
            guard !Task.isCancelled else { return }
            toast = nil
        }
    }
}

#Preview {
    CameraScreen()
        .environment(CameraStore())
}
