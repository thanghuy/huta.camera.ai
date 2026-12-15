import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).

/// Scores how well the detected people fit a shot mode's guide frame.
/// Who is scored is decided by `PersonTracker` (stable across frames, strangers ignored).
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
        /// Half body with the hips hidden (seated behind a table, arms in front): the hips
        /// sit this far below the shoulders, the larger of shoulder widths and head units
        /// (turning sideways narrows the shoulders, looking down shortens the head).
        static let torsoFromShoulders: CGFloat = 1.4
        static let torsoFromHead: CGFloat = 3.0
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

    /// One-shot match of a single frame, with no memory of earlier frames (tests,
    /// benchmarks). The camera goes through `PersonTracker` instead — see `match(tracked:)`.
    static func match(persons: [PoseSnapshot], mode: ShotMode, frame: GuideFrame) -> MatchResult {
        var tracker = PersonTracker()
        let tracked = tracker.update(observations(of: persons, coverage: mode.coverage), for: mode, now: 0)
        return match(tracked: tracked, mode: mode, frame: frame)
    }

    /// Scores the tracked subjects. `personCount` is the number of prominent people.
    static func match(tracked: PersonTracker.Frame, mode: ShotMode, frame: GuideFrame) -> MatchResult {
        let personCount = tracked.people.count
        guard mode.isGuided, tracked.subjects.count >= mode.requiredPeople, let first = tracked.subjects.first else {
            return MatchResult(state: .none, percent: 0, direction: nil, personCount: personCount, people: tracked.people)
        }
        let subject = tracked.subjects.dropFirst().reduce(first) { $0.union($1) }
        var result = score(subject: subject, frame: frame.rect, personCount: personCount)
        result.people = tracked.people
        return applying(cut: tracked.cuts.min { Self.priority(of: $0) < Self.priority(of: $1) }, to: result)
    }

    /// Every person with enough visible joints to count, with their outline and the box
    /// the coverage scores.
    static func observations(of persons: [PoseSnapshot], coverage: BodyCoverage) -> [PersonTracker.Observation] {
        persons.compactMap { observation(of: $0, coverage: coverage) }
    }

    static func observation(of person: PoseSnapshot, coverage: BodyCoverage) -> PersonTracker.Observation? {
        let visible = visibleJoints(of: person)
        guard visible.count >= Tuning.minJointsPerPerson else { return nil }
        let subject = subjectBox(visible: visible, coverage: coverage)
        return PersonTracker.Observation(
            outline: outlineBox(visible: visible),
            subject: subject,
            cut: subject.flatMap { CutChecker.issue(visible: visible, subject: $0, coverage: coverage) }
        )
    }

    /// A fit that would be `perfect` but crops the person badly is held at `close`, with
    /// the arrow that fixes the crop. Anything already below `perfect` keeps its own
    /// verdict and arrow: sizing and position come first.
    static func applying(cut: CutIssue?, to result: MatchResult) -> MatchResult {
        guard let cut else { return result }
        var result = result
        result.cut = cut
        if result.state == .perfect {
            result.state = .close
            result.percent = min(result.percent, Tuning.perfectFrom - 1)
            result.direction = cut.direction
        }
        return result
    }

    private static func priority(of cut: CutIssue) -> Int {
        CutIssue.allCases.firstIndex(of: cut) ?? CutIssue.allCases.count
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

        let body = Body(visible: visible, fallbackY: minY)
        let top = min(minY, body.headTop)

        let bottom: CGFloat
        switch coverage {
        case .fullBody:
            let feet = max(visible[.leftAnkle]?.y ?? -.infinity, visible[.rightAnkle]?.y ?? -.infinity)
            bottom = feet + Tuning.footFactor * (feet - top)
        case .halfBody:
            let hips = max(visible[.leftHip]?.y ?? -.infinity, visible[.rightHip]?.y ?? -.infinity)
            bottom = hips.isFinite ? hips : body.shoulderY + body.estimatedTorso
        case .headAndShoulders:
            bottom = body.shoulderY + Tuning.chestFactor * body.headUnit
        }

        let padding = Tuning.sidePadding * body.shoulderWidth
        return CGRect(x: minX - padding, y: top, width: maxX - minX + 2 * padding, height: max(bottom - top, 0))
    }

    /// Every visible joint, stretched up to the head top and padded at the sides (and
    /// below the ankles when they show) — the corner brackets drawn around a person.
    static func outlineBox(visible: [PoseJoint: CGPoint]) -> CGRect {
        let joints = boundingBox(of: visible.values)
        let body = Body(visible: visible, fallbackY: joints.minY)
        let top = min(joints.minY, body.headTop)
        let hasFeet = visible[.leftAnkle] != nil || visible[.rightAnkle] != nil
        let bottom = joints.maxY + (hasFeet ? Tuning.footFactor * (joints.maxY - top) : 0)
        let padding = Tuning.sidePadding * body.shoulderWidth
        return CGRect(x: joints.minX - padding, y: top, width: joints.width + 2 * padding, height: bottom - top)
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

/// Head and shoulder measurements shared by the subject and outline boxes.
private struct Body {
    let shoulderWidth: CGFloat
    let shoulderY: CGFloat
    /// Nose → neck, or a fraction of the shoulder width when that can't be measured.
    let headUnit: CGFloat
    let headY: CGFloat

    init(visible: [PoseJoint: CGPoint], fallbackY: CGFloat) {
        let left = visible[.leftShoulder], right = visible[.rightShoulder]
        shoulderWidth = left.flatMap { l in right.map { abs(l.x - $0.x) } } ?? 0
        switch (left, right) {
        case let (l?, r?): shoulderY = (l.y + r.y) / 2
        case let (l?, nil): shoulderY = l.y
        case let (nil, r?): shoulderY = r.y
        case (nil, nil): shoulderY = fallbackY
        }
        let neckY = visible[.neck]?.y ?? (shoulderWidth > 0 ? shoulderY : nil)
        let noseY = visible[.nose]?.y

        var headUnit = FrameMatcher.Tuning.headUnitFromShoulders * shoulderWidth
        if let noseY, let neckY { headUnit = abs(neckY - noseY) }
        self.headUnit = headUnit
        headY = noseY ?? neckY ?? shoulderY
    }

    var headTop: CGFloat { headY - FrameMatcher.Tuning.headTopFactor * headUnit }

    var estimatedTorso: CGFloat {
        max(FrameMatcher.Tuning.torsoFromShoulders * shoulderWidth, FrameMatcher.Tuning.torsoFromHead * headUnit)
    }
}
