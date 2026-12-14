import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
// Display strings and thumbnails live in `ShotMode+Style` (UI layer).

/// What the user is shooting. Each mode has its own guide frame per aspect ratio,
/// its own set of body parts that must be visible, and a number of people.
enum ShotMode: String, CaseIterable, Identifiable, Codable {
    case fullBody, halfBody, closeUp, couple, group

    var id: String { rawValue }

    /// Minimum number of people that must be in the frame.
    var requiredPeople: Int {
        switch self {
        case .fullBody, .halfBody, .closeUp: 1
        case .couple: 2
        case .group: 3
        }
    }

    /// Whether every detected person is scored (group), or only the `requiredPeople`
    /// largest ones (bystanders in the background are ignored).
    var scoresEveryone: Bool { self == .group }

    /// How much of each person must be visible.
    var coverage: BodyCoverage {
        switch self {
        case .fullBody: .fullBody
        case .halfBody, .couple, .group: .halfBody
        case .closeUp: .headAndShoulders
        }
    }

    /// Guide frame for an aspect ratio (design table, `docs/plan-new-flow-v2.md` appendix A.2).
    func guideFrame(for ratio: AspectRatio) -> GuideFrame {
        switch (self, ratio) {
        case (.fullBody, .r4_3): GuideFrame(percentLeft: 22, top: 14, width: 56, height: 72)
        case (.fullBody, .r16_9): GuideFrame(percentLeft: 25, top: 13, width: 50, height: 74)
        case (.fullBody, .r1_1): GuideFrame(percentLeft: 33, top: 12, width: 34, height: 78)
        case (.halfBody, .r4_3): GuideFrame(percentLeft: 19, top: 16, width: 62, height: 58)
        case (.halfBody, .r16_9): GuideFrame(percentLeft: 15, top: 18, width: 70, height: 50)
        case (.halfBody, .r1_1): GuideFrame(percentLeft: 22, top: 14, width: 56, height: 70)
        case (.closeUp, .r4_3): GuideFrame(percentLeft: 21, top: 20, width: 58, height: 44)
        case (.closeUp, .r16_9): GuideFrame(percentLeft: 17, top: 20, width: 66, height: 40)
        case (.closeUp, .r1_1): GuideFrame(percentLeft: 24, top: 16, width: 52, height: 56)
        case (.couple, .r4_3): GuideFrame(percentLeft: 12, top: 16, width: 76, height: 64)
        case (.couple, .r16_9): GuideFrame(percentLeft: 8, top: 16, width: 84, height: 60)
        case (.couple, .r1_1): GuideFrame(percentLeft: 12, top: 14, width: 76, height: 72)
        case (.group, .r4_3): GuideFrame(percentLeft: 6, top: 25, width: 88, height: 50)
        case (.group, .r16_9): GuideFrame(percentLeft: 4, top: 28, width: 92, height: 44)
        case (.group, .r1_1): GuideFrame(percentLeft: 6, top: 22, width: 88, height: 56)
        }
    }
}
