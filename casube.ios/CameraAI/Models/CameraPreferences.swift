import Foundation

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Camera toggles remembered across launches (decision D9): AUTO and the grid on; timer,
/// flash and voice off by default. Stored as JSON in UserDefaults by `CameraStore`.
struct CameraPreferences: Codable, Equatable {
    var autoCapture = true
    var timer: TimerOption = .off
    var flash = false
    var grid = true
    var voice = false

    static let defaults = CameraPreferences()

    /// Decodes saved preferences; missing or unreadable data gives the defaults, and a
    /// key missing from older data keeps its default.
    static func decode(_ data: Data?) -> CameraPreferences {
        guard let data, let saved = try? JSONDecoder().decode(CameraPreferences.self, from: data) else {
            return .defaults
        }
        return saved
    }

    func encoded() -> Data? {
        try? JSONEncoder().encode(self)
    }

    private enum CodingKeys: String, CodingKey {
        case autoCapture, timer, flash, grid, voice
    }

    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let fallback = CameraPreferences.defaults
        autoCapture = try container.decodeIfPresent(Bool.self, forKey: .autoCapture) ?? fallback.autoCapture
        timer = (try? container.decodeIfPresent(TimerOption.self, forKey: .timer)) ?? fallback.timer
        flash = try container.decodeIfPresent(Bool.self, forKey: .flash) ?? fallback.flash
        grid = try container.decodeIfPresent(Bool.self, forKey: .grid) ?? fallback.grid
        voice = try container.decodeIfPresent(Bool.self, forKey: .voice) ?? fallback.voice
    }
}
