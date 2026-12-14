import SwiftUI

/// Asks for camera access before the camera opens. "CHO PHÉP CAMERA" shows the system
/// prompt; "Để sau" goes to the denied screen (decided by `AppPhase`).
struct PermissionScreen: View {
    let onAllow: () -> Void
    let onLater: () -> Void

    var body: some View {
        PermissionLayout {
            IconBadge(systemName: Icon.camera)
            HeadingBlock(
                eyebrow: Eyebrow(L10n.Permission.eyebrow),
                title: L10n.Permission.title,
                message: L10n.Permission.body,
                alignment: .center
            )
        } actions: {
            PrimaryButton(title: L10n.Permission.allow, action: onAllow)
            Button(L10n.Permission.later, action: onLater)
                .buttonStyle(.textLink)
        }
    }
}

#if DEBUG
#Preview {
    PermissionScreen(onAllow: {}, onLater: {})
}
#endif
