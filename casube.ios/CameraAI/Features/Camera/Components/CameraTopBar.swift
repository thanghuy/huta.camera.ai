import SwiftUI

/// Camera top bar (48pt): flash · timer · "…" on the left, AUTO · aspect ratio on the right.
/// Flash is hidden when the active camera has none (usually the front camera).
struct CameraTopBar: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        HStack(spacing: 0) {
            if store.capabilities.hasFlash { CameraTool(.flash) }
            CameraTool(.timer)
            CameraTool(.more)
            Spacer(minLength: 0)
            CameraTool(.autoCapture)
            ratioPill
        }
        .padding(.horizontal, AppLayout.Camera.topBarHorizontal)
        .frame(height: Sizes.topBar)
    }

    private var ratioPill: some View {
        let isOpen = store.openMenu == .aspectRatio
        return CameraPill(foreground: AppColor.Accent.base) {
            withAnimation(Motion.fade) { store.toggleMenu(.aspectRatio) }
        } label: {
            Text(verbatim: store.aspectRatio.rawValue)
            Image(systemName: Icon.chevronDown)
                .iconStyle(.chevron)
                .rotationEffect(.degrees(isOpen ? 180 : 0))
        }
        .accessibilityLabel(Text(L10n.Camera.A11y.aspectRatio(store.aspectRatio.rawValue)))
    }
}
