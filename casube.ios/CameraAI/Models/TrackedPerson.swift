// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
import CoreGraphics

/// A person the camera keeps track of from frame to frame (see `PersonTracker`).
struct TrackedPerson: Equatable, Identifiable {
    /// Stays the same while the person stays in view, whatever order Vision lists people in.
    var id: Int
    /// A loose box around the person — head top to the lowest visible joint — smoothed
    /// over frames, in preview space.
    var outline: CGRect
    /// Whether this person is the one (or one of those) being scored against the guide frame.
    var isSubject: Bool
}
