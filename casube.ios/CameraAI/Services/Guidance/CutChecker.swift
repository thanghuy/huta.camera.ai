import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Finds where the photo's edges cut a person badly (`CutIssue`), from the joints the matcher
/// already trusts (preview space, origin top-left) and the person's scored box.
enum CutChecker {
    /// Starting values — tune on a real device.
    enum Tuning {
        /// The head top (or feet) this close to the top (bottom) edge counts as touching it.
        static let edgeBand: CGFloat = 0.01
        /// A knee / elbow this close to the bottom edge, or past it, counts as cut by it.
        static let jointBand: CGFloat = 0.04
    }

    static func issue(visible: [PoseJoint: CGPoint], subject: CGRect, coverage: BodyCoverage) -> CutIssue? {
        if subject.minY < Tuning.edgeBand { return .headClipped }
        if coverage == .fullBody {
            return subject.maxY > 1 - Tuning.edgeBand ? .feetClipped : nil
        }
        let limit = 1 - Tuning.jointBand
        let slicedJoint = (visible[.leftKnee]?.y ?? 0) >= limit || (visible[.rightKnee]?.y ?? 0) >= limit
            || (visible[.leftElbow]?.y ?? 0) >= limit || (visible[.rightElbow]?.y ?? 0) >= limit
        return slicedJoint ? .jointAtBottomEdge : nil
    }
}
