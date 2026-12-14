import AVFoundation
import UIKit

/// Camera authorization: reads the status, shows the system prompt, opens Settings.
/// Maps AVFoundation's status to the pure `AppPhase.CameraAuthorization`.
enum CameraPermission {
    static var status: AppPhase.CameraAuthorization {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .authorized
        case .notDetermined: .notDetermined
        case .restricted: .restricted
        case .denied: .denied
        @unknown default: .denied
        }
    }

    /// Shows the system prompt the first time; afterwards returns the stored answer.
    static func request() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    /// The app's page in the Settings app.
    @MainActor
    static func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
