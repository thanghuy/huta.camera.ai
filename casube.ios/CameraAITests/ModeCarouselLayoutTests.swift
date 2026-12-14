import SwiftUI
import XCTest
@testable import CameraAI

/// The strip holds many more items than fit. Its width must stay the width it is offered:
/// the item width is derived from it, so growing with the content feeds back until layout
/// produces NaN and the camera screen crashes.
@MainActor
final class ModeCarouselLayoutTests: XCTestCase {
    func testStripStaysAsWideAsItsContainer() async throws {
        let screen = CGRect(x: 0, y: 0, width: 390, height: 200)
        var measured: CGFloat = 0
        let strip = ModeCarousel(selection: .constant(.fullBody))
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { measured = $0 }
        let window = UIWindow(frame: screen)
        window.rootViewController = UIHostingController(rootView: VStack { strip })
        window.isHidden = false
        defer { window.isHidden = true }

        try await Task.sleep(for: .milliseconds(300))

        XCTAssertEqual(measured, screen.width, accuracy: 0.5)
    }
}
