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
            if store.shotMode.isGuided { CameraTool(.autoCapture) }
            AspectRatioMenu()
        }
        .padding(.horizontal, AppLayout.Camera.topBarHorizontal)
        .frame(height: Sizes.topBar)
    }
}
