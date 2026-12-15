import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
// Everything about a mode is its row in `ShotSpec.all`; `ShotMode+Style` shows its strings.

/// What the user is shooting. The case is the mode's stable identity (saved across launches:
/// never rename one); what the mode is lives in its `ShotSpec` row, and the order of
/// `ShotSpec.all` (not of these cases) is the order of the mode strip.
enum ShotMode: String, CaseIterable, Identifiable, Codable {
    /// Objects, scenery, anything: no guide frame and no scoring — a plain camera.
    case free
    case fullBody, halfBody, closeUp, couple, group
    /// Added after the first six; the strip order is `ShotSpec.all`, not this list.
    case seated, thirdLeft, thirdRight, scene

    var id: String { rawValue }

    /// The modes in mode-strip order (`ShotSpec.all`).
    static var ordered: [ShotMode] { ShotSpec.modes }

    /// The mode's description: people, cut-off point and guide-frame layout (`ShotSpec`).
    var spec: ShotSpec { ShotSpec.spec(for: self) }

    /// Minimum number of people that must be in the frame.
    var requiredPeople: Int { spec.requiredPeople }

    /// Whether this mode has a guide frame and scores the people in it.
    var isGuided: Bool { spec.isGuided }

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
