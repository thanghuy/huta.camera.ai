import SwiftUI

/// The camera held sideways (design 20, 844×390), laid out in landscape coordinates;
/// `CameraScreen` turns it upright on the portrait-locked screen. Left to right: tools
/// (flash · timer · "…" · AUTO), the preview box lying down, the shot-mode list, and
/// flip · shutter · gallery. There is no ratio button: the ratio chosen upright is kept.
struct CameraLandscapeLayout<Preview: View>: View {
    /// Room around the layout, in its own (landscape) coordinates: the safe area, and at
    /// least the design's 20 at the screen ends.
    let insets: EdgeInsets
    let onFlip: () -> Void
    @ViewBuilder var preview: Preview

    @Environment(CameraStore.self) private var store

    var body: some View {
        @Bindable var store = store
        HStack(spacing: 0) {
            VStack(spacing: AppLayout.CameraLandscape.toolGap) {
                if store.capabilities.hasFlash { CameraTool(.flash) }
                CameraTool(.timer)
                CameraTool(.more)
                if store.shotMode.isGuided { CameraTool(.autoCapture) }
            }
            .frame(width: AppLayout.CameraLandscape.toolColumn)

            Viewfinder(aspectRatio: store.aspectRatio) {
                preview
            }

            ModeList(selection: $store.shotMode, isLocked: store.isModeLocked)
                .frame(width: AppLayout.CameraLandscape.modeColumn)

            ShutterRow(
                state: store.displayMatchState,
                isCountingDown: store.isCountingDown,
                axis: .vertical,
                lastPhoto: store.lastCapture?.image,
                onOpenGallery: store.isCountingDown ? nil : { store.openGallery() },
                onShutter: { store.shutterTapped() },
                onFlip: onFlip
            )
            .frame(width: AppLayout.CameraLandscape.shutterColumn)
        }
        .padding(insets)
        .background(AppColor.Surface.base)
    }
}
