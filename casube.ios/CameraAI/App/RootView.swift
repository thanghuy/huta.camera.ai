import SwiftUI

/// Onboarding is shown only until the user taps "Bắt đầu" once; after that the
/// app opens straight on the camera. The camera is the root (not pushed), so
/// there's no way to swipe back to onboarding.
struct RootView: View {
    static let hasOnboardedKey = "cameraai.hasOnboarded"

    @State private var store = CameraStore()
    @AppStorage(RootView.hasOnboardedKey) private var hasOnboarded = false

    #if DEBUG
    private static var didApplyOnboardingReset = false
    #endif

    init() {
        #if DEBUG
        // Dev shortcut: `--onboarding` launch argument resets the flag (once per
        // launch) so the onboarding screen can be checked again.
        if !Self.didApplyOnboardingReset, CommandLine.arguments.contains("--onboarding") {
            Self.didApplyOnboardingReset = true
            UserDefaults.standard.set(false, forKey: Self.hasOnboardedKey)
        }
        #endif
    }

    var body: some View {
        Group {
            if showsCamera {
                CameraScreen()
                    .transition(.opacity)
            } else {
                OnboardingScreen(onStart: {
                    withAnimation(.easeInOut(duration: 0.3)) { hasOnboarded = true }
                })
                .transition(.opacity)
            }
        }
        .environment(store)
    }

    private var showsCamera: Bool {
        #if DEBUG
        // Dev shortcut: `--camera` launch argument jumps straight to the camera
        // (without persisting the onboarding flag).
        if CommandLine.arguments.contains("--camera") { return true }
        #endif
        return hasOnboarded
    }
}

#Preview {
    RootView()
}
