import SwiftUI

/// Shown when the camera is off for the app (denied, restricted, or "Để sau"). Same layout
/// as `PermissionScreen`: badge, headline, then the three steps, with "MỞ CÀI ĐẶT" and a
/// quiet "Xem lại giới thiệu" pinned to the bottom.
/// "MỞ CÀI ĐẶT" opens the app's Settings page — or, if the app has never asked yet
/// (the user tapped "Để sau"), shows the system prompt, because Settings has no camera
/// switch until the app has asked once. Coming back from Settings with access granted
/// lands on the camera (`RootView` re-reads the status when the app becomes active).
struct PermissionDeniedScreen: View {
    let onOpenSettings: () -> Void
    let onReplayIntro: () -> Void

    private static let steps = [
        L10n.PermissionDenied.stepOpenSettings,
        L10n.PermissionDenied.stepChooseApp,
        L10n.PermissionDenied.stepEnableCamera,
    ]

    var body: some View {
        PermissionLayout {
            IconBadge(
                systemName: Icon.cameraDenied,
                tint: AppColor.Text.secondary,
                fill: AppColor.Control.row
            )
            HeadingBlock(
                title: L10n.PermissionDenied.title,
                message: L10n.PermissionDenied.body,
                alignment: .center
            )
            NumberedSteps(steps: Self.steps)
        } actions: {
            PrimaryButton(title: L10n.PermissionDenied.openSettings, action: onOpenSettings)
            Button(L10n.PermissionDenied.replayIntro, action: onReplayIntro)
                .buttonStyle(.textLink)
        }
    }
}

#if DEBUG
#Preview {
    PermissionDeniedScreen(onOpenSettings: {}, onReplayIntro: {})
}
#endif
