import XCTest
@testable import CameraAI

final class AppPhaseTests: XCTestCase {
    func testFirstLaunchShowsOnboarding() {
        for camera in [AppPhase.CameraAuthorization.notDetermined, .authorized, .denied] {
            XCTAssertEqual(AppPhase.resolve(onboardingSeen: false, camera: camera), .onboarding)
        }
    }

    func testAfterOnboardingFollowsCameraAuthorization() {
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .notDetermined), .permission)
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .authorized), .camera)
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .denied), .denied)
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .restricted), .denied)
    }

    func testLaterGoesToTheDeniedScreen() {
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .notDetermined, permissionDeferred: true), .denied)
        // Already granted: "later" no longer matters.
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .authorized, permissionDeferred: true), .camera)
    }

    func testReplayingTheIntroWins() {
        XCTAssertEqual(AppPhase.resolve(onboardingSeen: true, camera: .denied, replayingIntro: true), .onboarding)
    }
}
