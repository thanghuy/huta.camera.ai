import SwiftUI
import UIKit

/// Frame 04 — live pose camera: permission gate, viewfinder + AI overlay,
/// zoom/aspect/mode controls, pose library, shutter → crop → save.
struct CameraScreen: View {
    @Environment(CameraStore.self) private var store

    private enum Permission {
        case checking, granted, denied
    }

    @State private var permission: Permission = .checking
    @State private var controller = CameraController()
    @State private var detector = PoseDetector()
    @State private var toastDismissTask: Task<Void, Never>?

    var body: some View {
        @Bindable var store = store
        ZStack {
            AppColor.Surface.camera.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                Viewfinder(
                    state: store.displayMatchState,
                    mode: store.mode,
                    aspectRatio: store.aspectRatio
                ) {
                    viewfinderContent
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(AppLayout.Camera.viewfinderPadding)

                ZoomSelector(zoom: $store.zoom)
                    .padding(.bottom, Spacing.xl)

                actionRow
                    .padding(.top, Spacing.xs)
                    .padding(.horizontal, AppLayout.Camera.actionRowHorizontal)
                    .padding(.bottom, Spacing.lg)

                ModeSelector(mode: $store.mode) {
                    store.isPoseLibraryOpen = true
                }
                .padding(.horizontal, AppLayout.Camera.controlsHorizontal)
                .padding(.bottom, Spacing.md)

                #if DEBUG
                MatchStateDevSwitch(manualState: $store.manualMatchState)
                    .padding(.bottom, Spacing.sm)
                #endif
            }

            if store.showSavedToast {
                SavedToast()
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, AppLayout.Camera.toastBottom)
            }
        }
        .preferredColorScheme(.dark)
        // Tap-outside closes the aspect popup; keyed as overlay so it sits above all chrome.
        .overlay {
            if store.isAspectMenuOpen {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(Motion.menu) { store.isAspectMenuOpen = false }
                    }
                    .overlay(alignment: .topTrailing) {
                        AspectRatioMenu(aspectRatio: $store.aspectRatio, isMenuOpen: $store.isAspectMenuOpen)
                            .padding(.top, AppLayout.Camera.aspectMenuTop)
                            .padding(.trailing, AppLayout.Camera.aspectMenuTrailing)
                    }
            }
        }
        .sheet(isPresented: $store.isPoseLibraryOpen) {
            PoseLibrarySheet().environment(store)
        }
        .sheet(isPresented: $store.isPhotoLibraryOpen) {
            PhotoLibrarySheet()
        }
        .sheet(isPresented: $store.isSettingsOpen) {
            SettingsSheet()
        }
        .task { await startCamera() }
        .onDisappear { controller.stop() }
        .onChange(of: store.zoom) { _, newZoom in
            controller.setZoom(newZoom)
        }
        .onChange(of: store.mode) { _, newMode in
            if newMode == .nhom { store.matchState = .none }
        }
        .animation(Motion.fade, value: store.showSavedToast)
    }

    // MARK: - Sections

    private var topBar: some View {
        HStack {
            HStack(spacing: Spacing.xl) {
                Image(systemName: Icon.flash)
                    .iconStyle(.toolbar)
                    .foregroundStyle(AppColor.Foreground.accent)
                Image(systemName: Icon.gridToggle)
                    .iconStyle(.toolbar)
                    .foregroundStyle(AppColor.Foreground.accent)
                Button {
                    store.isSettingsOpen = true
                } label: {
                    Image(systemName: Icon.settings)
                        .iconStyle(.toolbar)
                        .foregroundStyle(AppColor.Foreground.accent)
                        // Grow the hit area toward the HIG target without shifting the layout.
                        .contentShape(Rectangle().inset(by: -Spacing.lg))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(L10n.Camera.settingsButton))
            }
            Spacer()
            HStack(spacing: Spacing.md) {
                HStack(spacing: Spacing.sm) {
                    Image(systemName: Icon.layers)
                        .iconStyle(.inline)
                        .foregroundStyle(AppColor.Foreground.onDark)
                    Text(verbatim: L10n.Camera.layerCountPlaceholder)
                        .textStyle(.label)
                        .foregroundStyle(AppColor.Foreground.onDark)
                }
                .padding(.vertical, Spacing.sm)
                .padding(.horizontal, Spacing.md)
                .background(AppColor.Overlay.controlFill, in: RoundedRectangle(cornerRadius: Radius.control))

                AspectRatioButton(
                    aspectRatio: Bindable(store).aspectRatio,
                    isMenuOpen: Bindable(store).isAspectMenuOpen
                )
            }
        }
        .padding(.horizontal, AppLayout.Camera.topBarHorizontal)
        .padding(.top, AppLayout.Camera.topBarTop)
    }

    @ViewBuilder
    private var viewfinderContent: some View {
        switch permission {
        case .granted:
            CameraPreview(session: controller.session)
        case .checking:
            AppColor.Surface.viewfinder
        case .denied:
            VStack(spacing: Spacing.lg) {
                Image(systemName: Icon.cameraDenied)
                    .iconStyle(.hero)
                    .foregroundStyle(AppColor.Foreground.secondary)
                Text(L10n.Camera.permissionTitle)
                    .textStyle(.bodyEmphasis)
                    .foregroundStyle(AppColor.Foreground.onDark)
                Text(L10n.Camera.permissionMessage)
                    .textStyle(.footnote)
                    .foregroundStyle(AppColor.Foreground.secondary)
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text(L10n.Camera.openSettings)
                        .textStyle(.callout)
                        .foregroundStyle(AppColor.Foreground.onPrimary)
                        .padding(.vertical, Spacing.md)
                        .padding(.horizontal, Spacing.xxl)
                        .background(AppColor.Surface.selected, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .multilineTextAlignment(.center)
            .padding(Spacing.xxxl)
        }
    }

    private var actionRow: some View {
        HStack {
            Button {
                store.isPhotoLibraryOpen = true
            } label: {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: Radius.button)
                        .fill(Gradients.photoButton)
                    Image(systemName: Icon.photoLibrary)
                        .iconStyle(.button)
                        .foregroundStyle(AppColor.Foreground.accent)
                        .padding(Spacing.sm)
                }
                .frame(width: Sizes.actionButton, height: Sizes.actionButton)
            }
            .buttonStyle(.plain)

            Spacer()

            ShutterButton(state: store.displayMatchState) {
                capturePhoto()
            }

            Spacer()

            Button {
                controller.flip()
            } label: {
                Image(systemName: Icon.flipCamera)
                    .iconStyle(.toolbar)
                    .foregroundStyle(AppColor.Foreground.onDark)
                    .frame(width: Sizes.actionButton, height: Sizes.actionButton)
                    .background(Gradients.glass, in: RoundedRectangle(cornerRadius: Radius.button))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Camera / AI pipeline

    private func startCamera() async {
        let granted = await CameraController.requestPermission()
        permission = granted ? .granted : .denied
        guard granted else { return }

        let store = store
        let detector = detector
        controller.onFrame = { pixelBuffer, orientation in
            // Group mode is UI-only (no real multi-person scoring in the MVP).
            guard store.mode != .nhom else { return }
            guard let live = detector.detect(in: pixelBuffer, orientation: orientation) else { return }

            let reference = store.selectedPose?.keypoints ?? .standing()
            let target = store.mode == .can ? reference.upperBody : reference
            let result = PoseMatcher.match(live: live, reference: target)

            DispatchQueue.main.async {
                store.matchState = result.state
            }
        }
        controller.start()
        controller.setZoom(store.zoom)
    }

    private func capturePhoto() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let ratio = store.aspectRatio
        controller.capturePhoto { image in
            guard let image else { return }
            Task {
                do {
                    try await PhotoSaver.save(image, croppedTo: ratio)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    showToast()
                } catch {
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                }
            }
        }
    }

    private func showToast() {
        toastDismissTask?.cancel()
        store.showSavedToast = true
        toastDismissTask = Task {
            try? await Task.sleep(for: Motion.Timing.toastVisible)
            guard !Task.isCancelled else { return }
            store.showSavedToast = false
        }
    }
}

#Preview {
    CameraScreen()
        .environment(CameraStore())
}
