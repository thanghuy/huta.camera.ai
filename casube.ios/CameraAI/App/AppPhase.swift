// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Which top-level screen the app shows. `RootView` switches on it; it is re-resolved
/// whenever an input changes (including when the app comes back from Settings).
enum AppPhase: String, Equatable {
    case onboarding
    case permission
    case denied
    case camera

    /// Camera authorization, mirrored from AVFoundation so this file stays pure.
    enum CameraAuthorization: Equatable {
        case notDetermined
        case authorized
        case denied
        case restricted
    }

    /// - Parameters:
    ///   - onboardingSeen: the user reached the permission screen at least once.
    ///   - permissionDeferred: "Để sau" on the permission screen (this launch only).
    ///   - replayingIntro: "Xem lại giới thiệu" on the denied screen.
    static func resolve(
        onboardingSeen: Bool,
        camera: CameraAuthorization,
        permissionDeferred: Bool = false,
        replayingIntro: Bool = false
    ) -> AppPhase {
        if replayingIntro || !onboardingSeen { return .onboarding }
        switch camera {
        case .authorized: return .camera
        case .denied, .restricted: return .denied
        case .notDetermined: return permissionDeferred ? .denied : .permission
        }
    }
}
