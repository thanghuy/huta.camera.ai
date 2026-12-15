import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
// Display strings and thumbnails live in `ShotMode+Style` (UI layer).

/// What the user is shooting. Each mode has its own guide frame per aspect ratio,
/// its own set of body parts that must be visible, and a number of people.
enum ShotMode: String, CaseIterable, Identifiable, Codable {
    /// Objects, scenery, anything: no guide frame and no scoring — a plain camera.
    case free
    case fullBody, halfBody, closeUp, couple, group

    var id: String { rawValue }

    /// The mode's description: people, cut-off point and guide-frame layout (`ShotSpec`).
    var spec: ShotSpec { ShotSpec.spec(for: self) }

    /// Minimum number of people that must be in the frame.
    var requiredPeople: Int { spec.requiredPeople }

    /// Whether this mode has a guide frame and scores the people in it.
    var isGuided: Bool { self != .free }

    /// Whether every detected person is scored (group), or only the `requiredPeople`
    /// largest ones (bystanders in the background are ignored).
    var scoresEveryone: Bool { spec.scoresEveryone }

    /// How much of each person must be visible.
    var coverage: BodyCoverage { spec.cropPoint?.coverage ?? .halfBody }

    /// Guide frame for an aspect ratio, computed from the spec (`GuideFrameBuilder`).
    func guideFrame(for ratio: AspectRatio) -> GuideFrame {
        GuideFrameBuilder.frame(for: spec, ratio: ratio)
    }

    /// Guide frame in the preview box, upright or held sideways.
    func guideFrame(for ratio: AspectRatio, isLandscape: Bool) -> GuideFrame {
        GuideFrameBuilder.frame(for: spec, ratio: ratio, isLandscape: isLandscape)
    }
}
