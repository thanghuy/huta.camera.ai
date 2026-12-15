// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// The small icon in a shot mode's chip. A plain list of pictures, not SF Symbol names:
/// `ShotMode+Style` maps each one to its symbol, so this file stays free of SwiftUI.
enum ModeGlyph: CaseIterable {
    /// A landscape: the free mode.
    case landscape
    /// A whole person standing.
    case standing
    /// A person, head to waist.
    case halfBody
    /// A head and shoulders.
    case face
    /// A person sitting.
    case seated
    /// A person on the left third line.
    case leftThird
    /// A person on the right third line.
    case rightThird
    /// A small person with the scene around.
    case personInScene
    /// Two people.
    case pair
    /// Three or more people.
    case crowd
}
