// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Self-timer setting; the top-bar button cycles off → 3s → 10s → off.
enum TimerOption: Int, CaseIterable, Codable {
    case off = 0
    case threeSeconds = 3
    case tenSeconds = 10

    var seconds: Int { rawValue }

    var next: TimerOption {
        switch self {
        case .off: .threeSeconds
        case .threeSeconds: .tenSeconds
        case .tenSeconds: .off
        }
    }
}
