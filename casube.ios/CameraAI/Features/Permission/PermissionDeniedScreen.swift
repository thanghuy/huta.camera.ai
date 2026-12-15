import SwiftUI

/// Shown when the camera is off for the app (denied, restricted, or "Để sau").
/// "MỞ CÀI ĐẶT" opens the app's Settings page — or, if the app has never asked yet
/// (the user tapped "Để sau"), shows the system prompt, because Settings has no camera
/// switch until the app has asked once. Coming back from Settings with access granted
/// lands on the camera (`RootView` re-reads the status when the app becomes active).
/// Built on the standard `ContentUnavailableView`.
struct PermissionDeniedScreen: View {
    let onOpenSettings: () -> Void
    let onReplayIntro: () -> Void

    private static let steps = [
        L10n.PermissionDenied.stepOpenSettings,
        L10n.PermissionDenied.stepChooseApp,
        L10n.PermissionDenied.stepEnableCamera,
    ]

    var body: some View {
        ContentUnavailableView {
            Label(L10n.PermissionDenied.title, systemImage: Icon.cameraDenied)
        } description: {
            VStack(spacing: AppLayout.Screen.gutter) {
                Text(L10n.PermissionDenied.body)
                NumberedSteps(steps: Self.steps)
            }
        } actions: {
            Button(L10n.PermissionDenied.openSettings, action: onOpenSettings)
                .buttonStyle(.borderedProminent)
            Button(L10n.PermissionDenied.replayIntro, action: onReplayIntro)
        }
        .tint(AppColor.Accent.base)
        .background(AppColor.Surface.base.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

#if DEBUG
#Preview {
    PermissionDeniedScreen(onOpenSettings: {}, onReplayIntro: {})
}
#endif
