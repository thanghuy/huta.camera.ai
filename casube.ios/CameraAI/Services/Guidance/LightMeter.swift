import Foundation

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).

/// Decides whether the scene is too dark to guide, from the camera's EXIF
/// BrightnessValue (APEX Bv). Both directions need the reading to hold for a while,
/// so a passing shadow doesn't flip the UI.
struct LightMeter {
    enum Tuning {
        /// Dark when brightness stays below this…
        static let darkBelow = -1.5
        /// …and bright again when it stays above this.
        static let brightAbove = -0.5
        static let holdDuration: TimeInterval = 1
    }

    private(set) var isDark = false
    private var crossingSince: TimeInterval?

    /// `brightness` is nil when the frame has no EXIF value: the verdict is kept.
    @discardableResult
    mutating func feed(brightness: Double?, now: TimeInterval) -> Bool {
        guard let brightness else { return isDark }
        let crossing = isDark ? brightness > Tuning.brightAbove : brightness < Tuning.darkBelow
        if !crossing {
            crossingSince = nil
        } else if let since = crossingSince {
            if now - since >= Tuning.holdDuration {
                isDark.toggle()
                crossingSince = nil
            }
        } else {
            crossingSince = now
        }
        return isDark
    }

    mutating func reset() {
        isDark = false
        crossingSince = nil
    }
}
