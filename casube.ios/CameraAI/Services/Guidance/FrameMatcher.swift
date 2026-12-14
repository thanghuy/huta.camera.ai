import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).

/// Scores how well the detected people fit a shot mode's guide frame.
///
/// The user doesn't have to strike a pose — only stand in the frame. So for each person
/// we check the body parts the mode needs are visible, estimate the box the person
/// occupies (joints + head top / feet / arms padding), and compare that box with the
/// guide frame: size (too small → come closer, too big → step back) and centre offset
/// (→ an arrow). All points are in PREVIEW space (see `PreviewMapping`).
enum FrameMatcher {
    /// Starting values — tune on a real device (`docs/plan-new-flow-v2.md`, appendix A.3).
    enum Tuning {
        static let minJointConfidence = 0.3
        /// Joints this far outside the preview still count (detection jitter at the edges).
        static let edgeMargin: CGFloat = 0.02
        /// A person needs this many confident on-screen joints to be counted at all.
        static let minJointsPerPerson = 4
        /// The head top sits this many "head units" (nose → neck) above the nose.
        static let headTopFactor: CGFloat = 0.9
        /// Full body: feet extend below the ankles by this fraction of the body height.
        static let footFactor: CGFloat = 0.04
        /// Close-up: the box ends this many head units below the shoulder line.
        static let chestFactor: CGFloat = 0.6
        /// Width added on each side, as a fraction of the shoulder width.
        static let sidePadding: CGFloat = 0.15
        /// Head unit when the neck can't be estimated, as a fraction of the shoulder width.
        static let headUnitFromShoulders: CGFloat = 0.5
        /// |size ratio − 1| within the tolerance scores 1; the score reaches 0 at tolerance + falloff.
        static let sizeTolerance: CGFloat = 0.12
        static let sizeFalloff: CGFloat = 0.6
        /// Centre offset (fraction of the frame size) within the tolerance scores 1.
        static let offsetTolerance: CGFloat = 0.08
        static let offsetFalloff: CGFloat = 0.5
        /// Percent thresholds: below `farBelow` → far, from `perfectFrom` → perfect.
        static let farBelow = 50
        static let perfectFrom = 90
        /// Above this size ratio the subject is told to step back whatever the offset.
        static let tooBig: CGFloat = 1.25
    }

    static func match(persons: [PoseSnapshot], mode: ShotMode, frame: GuideFrame) -> MatchResult {
        var personCount = 0
        var boxes: [CGRect] = []
        boxes.reserveCapacity(persons.count)
        var people: [CGRect] = []
        for person in persons {
            let visible = visibleJoints(of: person)
            if visible.count >= Tuning.minJointsPerPerson {
                personCount += 1
                people.append(boundingBox(of: visible.values))
            }
            if let box = subjectBox(visible: visible, coverage: mode.coverage) { boxes.append(box) }
        }

        guard mode.isGuided, boxes.count >= mode.requiredPeople else {
            return MatchResult(state: .none, percent: 0, direction: nil, personCount: personCount, people: people)
        }
        if !mode.scoresEveryone, boxes.count > mode.requiredPeople {
            boxes.sort { $0.area > $1.area }
            boxes.removeLast(boxes.count - mode.requiredPeople)
        }
        let subject = boxes.dropFirst().reduce(boxes[0]) { $0.union($1) }

        var result = score(subject: subject, frame: frame.rect, personCount: personCount)
        result.people = people
        return result
    }

    /// Compares the subject's box with the guide frame.
    static func score(subject: CGRect, frame: CGRect, personCount: Int) -> MatchResult {
        let sizeRatio = max(subject.width / frame.width, subject.height / frame.height)
        let sizeScore = falloff(abs(sizeRatio - 1), tolerance: Tuning.sizeTolerance, range: Tuning.sizeFalloff)

        let dx = (subject.midX - frame.midX) / frame.width
        let dy = (subject.midY - frame.midY) / frame.height
        let positionScore = falloff(max(abs(dx), abs(dy)), tolerance: Tuning.offsetTolerance, range: Tuning.offsetFalloff)

        let percent = Int((sizeScore * positionScore * 100).rounded())
        let state: MatchState = percent >= Tuning.perfectFrom ? .perfect : (percent < Tuning.farBelow ? .far : .close)

        var direction: MoveDirection?
        if state != .perfect {
            if sizeRatio > Tuning.tooBig {
                direction = .back
            } else if sizeScore < positionScore {
                direction = sizeRatio < 1 ? .closer : .back
            } else if abs(dx) >= abs(dy) {
                direction = dx > 0 ? .left : .right
            } else {
                direction = dy > 0 ? .up : .down
            }
        }
        return MatchResult(state: state, percent: percent, direction: direction, personCount: personCount)
    }

    /// The box a person occupies in preview space, or nil when the body parts the
    /// coverage needs aren't all visible.
    static func subjectBox(of person: PoseSnapshot, coverage: BodyCoverage) -> CGRect? {
        subjectBox(visible: visibleJoints(of: person), coverage: coverage)
    }

    private static func subjectBox(visible: [PoseJoint: CGPoint], coverage: BodyCoverage) -> CGRect? {
        for group in coverage.requiredJointGroups where !group.contains(where: { visible[$0] != nil }) {
            return nil
        }

        let boxJoints = coverage.boxJoints
        var minX = CGFloat.infinity, maxX = -CGFloat.infinity, minY = CGFloat.infinity
        for (joint, point) in visible where boxJoints.contains(joint) {
            minX = min(minX, point.x)
            maxX = max(maxX, point.x)
            minY = min(minY, point.y)
        }
        guard minX <= maxX else { return nil }

        let left = visible[.leftShoulder], right = visible[.rightShoulder]
        let shoulderWidth = left.flatMap { l in right.map { abs(l.x - $0.x) } } ?? 0
        let shoulderY: CGFloat
        switch (left, right) {
        case let (l?, r?): shoulderY = (l.y + r.y) / 2
        case let (l?, nil): shoulderY = l.y
        case let (nil, r?): shoulderY = r.y
        case (nil, nil): shoulderY = minY
        }
        let neckY = visible[.neck]?.y ?? (shoulderWidth > 0 ? shoulderY : nil)
        let noseY = visible[.nose]?.y

        var headUnit = Tuning.headUnitFromShoulders * shoulderWidth
        if let noseY, let neckY { headUnit = abs(neckY - noseY) }
        let headY = noseY ?? neckY ?? shoulderY
        let top = min(minY, headY - Tuning.headTopFactor * headUnit)

        let bottom: CGFloat
        switch coverage {
        case .fullBody:
            let feet = max(visible[.leftAnkle]?.y ?? -.infinity, visible[.rightAnkle]?.y ?? -.infinity)
            bottom = feet + Tuning.footFactor * (feet - top)
        case .halfBody:
            bottom = max(visible[.leftHip]?.y ?? -.infinity, visible[.rightHip]?.y ?? -.infinity)
        case .headAndShoulders:
            bottom = shoulderY + Tuning.chestFactor * headUnit
        }

        let padding = Tuning.sidePadding * shoulderWidth
        return CGRect(x: minX - padding, y: top, width: maxX - minX + 2 * padding, height: max(bottom - top, 0))
    }

    private static func boundingBox(of points: Dictionary<PoseJoint, CGPoint>.Values) -> CGRect {
        points.reduce(CGRect.null) { $0.union(CGRect(origin: $1, size: .zero)) }
    }

    /// Confident joints inside the preview (± a small margin).
    static func visibleJoints(of person: PoseSnapshot) -> [PoseJoint: CGPoint] {
        let low = -Tuning.edgeMargin, high = 1 + Tuning.edgeMargin
        var visible: [PoseJoint: CGPoint] = [:]
        visible.reserveCapacity(person.points.count)
        for (joint, point) in person.points
        where point.x >= low && point.x <= high && point.y >= low && point.y <= high
            && person.confidence(of: joint) >= Tuning.minJointConfidence {
            visible[joint] = point
        }
        return visible
    }

    /// 1 inside the tolerance, falling linearly to 0 over `range` beyond it.
    private static func falloff(_ error: CGFloat, tolerance: CGFloat, range: CGFloat) -> CGFloat {
        guard error > tolerance else { return 1 }
        return max(0, 1 - (error - tolerance) / range)
    }
}

private extension CGRect {
    var area: CGFloat { width * height }
}
