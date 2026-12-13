import XCTest
@testable import CameraAI

/// Tests for matcher guidance, per-joint errors, MatchSmoother, the badge
/// label helper and the skeleton topology. Pure logic — no camera/device.
final class PoseGuidanceTests: XCTestCase {

    // MARK: Helpers

    /// Hip center of `PoseSnapshot.standing()` — scaling around it keeps the
    /// person in place so only size changes.
    private let hipCenter = CGPoint(x: 0.5, y: 0.52)

    private func transformed(_ pose: PoseSnapshot, scale: CGFloat = 1, around center: CGPoint = .zero,
                             dx: CGFloat = 0, dy: CGFloat = 0) -> PoseSnapshot {
        var out = PoseSnapshot()
        for (joint, p) in pose.points {
            out.points[joint] = CGPoint(x: (p.x - center.x) * scale + center.x + dx,
                                        y: (p.y - center.y) * scale + center.y + dy)
        }
        out.confidences = pose.confidences
        return out
    }

    private func removing(_ joints: [PoseJoint], from pose: PoseSnapshot) -> PoseSnapshot {
        var out = pose
        for joint in joints {
            out.points[joint] = nil
            out.confidences[joint] = nil
        }
        return out
    }

    private func keeping(_ joints: [PoseJoint], from pose: PoseSnapshot) -> PoseSnapshot {
        removing(PoseJoint.allCases.filter { !joints.contains($0) }, from: pose)
    }

    private func fakeResult(score: Double, sizeRatio: Double = 1, coverage: Double = 1,
                        state: MatchState = .close, guidance: PoseGuidance = .hold) -> PoseMatchResult {
        PoseMatchResult(score: score, coverage: coverage, sizeRatio: sizeRatio, state: state,
                        guidance: guidance)
    }

    private var noneResult: PoseMatchResult {
        PoseMatchResult(score: 0, coverage: 0, sizeRatio: 0, state: .none, guidance: .none)
    }

    // MARK: Guidance

    func testIdenticalPoseHolds() {
        let ref = PoseSnapshot.standing()
        let result = PoseMatcher.match(live: ref, reference: ref)
        XCTAssertEqual(result.guidance.kind, .hold)
        XCTAssertEqual(result.guidance.hint, GuidanceText.hold)
    }

    func testEmptyLiveIsNotDetected() {
        let result = PoseMatcher.match(live: PoseSnapshot(), reference: .standing())
        XCTAssertEqual(result.guidance.kind, .notDetected)
        XCTAssertEqual(result.guidance, PoseGuidance.none)
    }

    func testPersonRightOfReferenceShiftsLeft() {
        let ref = PoseSnapshot.standing()
        let result = PoseMatcher.match(live: transformed(ref, dx: 0.15), reference: ref)
        guard case let .shift(dx, dy) = result.guidance.kind else {
            return XCTFail("expected shift, got \(result.guidance.kind)")
        }
        XCTAssertEqual(dx, -0.15, accuracy: 0.001) // move toward screen-left
        XCTAssertEqual(dy, 0, accuracy: 0.001)
        XCTAssertEqual(result.guidance.hint, GuidanceText.shiftLeft)
        XCTAssertEqual(result.state, .perfect) // shape is still perfect
    }

    func testPersonLeftOfReferenceShiftsRight() {
        let ref = PoseSnapshot.standing()
        let result = PoseMatcher.match(live: transformed(ref, dx: -0.12), reference: ref)
        guard case let .shift(dx, _) = result.guidance.kind else {
            return XCTFail("expected shift, got \(result.guidance.kind)")
        }
        XCTAssertGreaterThan(dx, 0)
        XCTAssertEqual(result.guidance.hint, GuidanceText.shiftRight)
    }

    func testPersonTooHighShiftsDown() {
        let ref = PoseSnapshot.standing()
        let result = PoseMatcher.match(live: transformed(ref, dy: -0.12), reference: ref)
        guard case let .shift(dx, dy) = result.guidance.kind else {
            return XCTFail("expected shift, got \(result.guidance.kind)")
        }
        XCTAssertEqual(dx, 0, accuracy: 0.001)
        XCTAssertEqual(dy, 0.12, accuracy: 0.001) // y down → move down
        XCTAssertEqual(result.guidance.hint, GuidanceText.shiftDown)
    }

    func testSmallOffsetDoesNotShift() {
        let ref = PoseSnapshot.standing()
        let result = PoseMatcher.match(live: transformed(ref, dx: 0.05, dy: -0.05), reference: ref)
        XCTAssertEqual(result.guidance.kind, .hold)
    }

    func testScaledDownMovesCloser() {
        let ref = PoseSnapshot.standing()
        let small = transformed(ref, scale: 0.4, around: hipCenter)
        let result = PoseMatcher.match(live: small, reference: ref)
        XCTAssertEqual(result.guidance.kind, .moveCloser)
        XCTAssertEqual(result.guidance.hint, GuidanceText.moveCloser)
        XCTAssertEqual(result.state, .far)
        XCTAssertEqual(result.sizeRatio, 0.4, accuracy: 0.01)
    }

    func testScaledUpMovesBack() {
        let ref = PoseSnapshot.standing()
        let big = transformed(ref, scale: 1.6, around: hipCenter)
        let result = PoseMatcher.match(live: big, reference: ref)
        XCTAssertEqual(result.guidance.kind, .moveBack)
        XCTAssertEqual(result.guidance.hint, GuidanceText.moveBack)
        XCTAssertEqual(result.state, .far)
        XCTAssertGreaterThan(result.sizeRatio, PoseMatcher.maxSizeRatio)
    }

    func testCutOffLegsMoveBack() {
        // Slightly too big AND legs out of frame → cut off.
        let ref = PoseSnapshot.standing()
        let big = transformed(ref, scale: 1.25, around: hipCenter)
        let cut = removing([.leftKnee, .rightKnee, .leftAnkle, .rightAnkle], from: big)
        let result = PoseMatcher.match(live: cut, reference: ref)
        XCTAssertEqual(result.guidance.kind, .moveBack)
        XCTAssertEqual(result.state, .far)
    }

    func testOnlyHugeUpperBodyVisibleMovesBack() {
        // Too few joints to score (state .none), but the ones seen are huge.
        let ref = PoseSnapshot.standing()
        let big = transformed(ref, scale: 2.5, around: CGPoint(x: 0.5, y: 0.3))
        let upper = keeping([.nose, .neck, .leftShoulder, .rightShoulder, .leftElbow, .rightElbow], from: big)
        let result = PoseMatcher.match(live: upper, reference: ref)
        XCTAssertEqual(result.state, .none)
        XCTAssertEqual(result.guidance.kind, .moveBack)
    }

    func testPartiallyVisibleNormalSizeIsNotDetected() {
        let ref = PoseSnapshot.standing()
        let upper = keeping([.nose, .neck, .leftShoulder, .rightShoulder, .leftElbow, .rightElbow], from: ref)
        let result = PoseMatcher.match(live: upper, reference: ref)
        XCTAssertEqual(result.state, .none)
        XCTAssertEqual(result.guidance.kind, .notDetected)
    }

    func testOneArmMovedAdjustsThatJoint() {
        // Live raised the right hand to the chin; reference has it down.
        let result = PoseMatcher.match(live: .handOnChin, reference: .standing())
        XCTAssertEqual(result.guidance.kind, .adjustJoint(.rightWrist))
        XCTAssertEqual(result.guidance.hint, "Hạ tay phải xuống")
    }

    func testArmTooLowIsRaised() {
        let result = PoseMatcher.match(live: .standing(), reference: .handOnChin)
        XCTAssertEqual(result.guidance.kind, .adjustJoint(.rightWrist))
        XCTAssertEqual(result.guidance.hint, "Nâng tay phải lên")
    }

    func testArmTooCloseToBodyIsExtended() {
        var ref = PoseSnapshot.standing()
        ref.points[.leftWrist] = CGPoint(x: 0.20, y: 0.49)
        let result = PoseMatcher.match(live: .standing(), reference: ref)
        XCTAssertEqual(result.guidance.kind, .adjustJoint(.leftWrist))
        XCTAssertEqual(result.guidance.hint, "Duỗi tay trái ra")
    }

    func testWrongPoseAdjustsJointNotMoveCloser() {
        // "Wrong pose" and "too far" can share a color; guidance tells them apart.
        var ref = PoseSnapshot.standing()
        ref.points[.leftElbow] = CGPoint(x: 0.38, y: 0.16)
        ref.points[.leftWrist] = CGPoint(x: 0.38, y: 0.02)
        ref.points[.rightElbow] = CGPoint(x: 0.62, y: 0.16)
        ref.points[.rightWrist] = CGPoint(x: 0.62, y: 0.02)
        ref.points[.leftKnee] = CGPoint(x: 0.30, y: 0.62)
        ref.points[.leftAnkle] = CGPoint(x: 0.20, y: 0.80)
        let result = PoseMatcher.match(live: .standing(), reference: ref)
        XCTAssertNotEqual(result.state, .perfect)
        guard case .adjustJoint = result.guidance.kind else {
            return XCTFail("expected adjustJoint, got \(result.guidance.kind)")
        }
    }

    // MARK: Joint errors

    func testJointErrorsZeroForIdenticalPose() {
        let ref = PoseSnapshot.standing()
        let result = PoseMatcher.match(live: ref, reference: ref)
        XCTAssertEqual(result.jointErrors.count, PoseJoint.allCases.count)
        for (joint, error) in result.jointErrors {
            XCTAssertEqual(error, 0, accuracy: 0.0001, "\(joint)")
        }
    }

    func testJointErrorsHighlightMovedJoint() {
        let result = PoseMatcher.match(live: .handOnChin, reference: .standing())
        let wrist = result.jointErrors[.rightWrist] ?? 0
        XCTAssertGreaterThan(wrist, 1.0) // ~1.16 torso lengths
        XCTAssertEqual(result.jointErrors[.leftWrist] ?? -1, 0, accuracy: 0.0001)
        let worst = result.jointErrors.max { $0.value < $1.value }?.key
        XCTAssertEqual(worst, .rightWrist)
    }

    func testJointErrorsAreScaleInvariant() {
        let ref = PoseSnapshot.standing()
        let moved = transformed(PoseSnapshot.handOnChin, scale: 0.8, dx: 0.1, dy: 0.1)
        let a = PoseMatcher.match(live: .handOnChin, reference: ref)
        let b = PoseMatcher.match(live: moved, reference: ref)
        XCTAssertEqual(a.jointErrors[.rightWrist] ?? 0, b.jointErrors[.rightWrist] ?? 1, accuracy: 0.001)
    }

    // MARK: MatchSmoother

    func testSmootherPassesThroughFirstFrame() {
        var smoother = MatchSmoother()
        let out = smoother.update(fakeResult(score: 0.9, state: .perfect))
        XCTAssertEqual(out.score, 0.9, accuracy: 0.0001)
        XCTAssertEqual(out.state, .perfect)
    }

    func testSmootherAveragesScore() {
        var smoother = MatchSmoother()
        _ = smoother.update(fakeResult(score: 1.0))
        let out = smoother.update(fakeResult(score: 0.0))
        XCTAssertEqual(out.score, 1.0 - MatchSmoother.scoreAlpha, accuracy: 0.0001)
    }

    func testSmootherStaysPerfectJustBelowEnterThreshold() {
        var smoother = MatchSmoother()
        XCTAssertEqual(smoother.update(fakeResult(score: 1.0)).state, .perfect)
        // Hovering between the exit (0.80) and enter (0.85) thresholds: no flip.
        for i in 0..<30 {
            let score = i.isMultiple(of: 2) ? 0.83 : 0.81
            XCTAssertEqual(smoother.update(fakeResult(score: score)).state, .perfect, "frame \(i)")
        }
        // Clearly below the exit threshold → drops to close.
        var last = MatchState.perfect
        for _ in 0..<30 { last = smoother.update(fakeResult(score: 0.70)).state }
        XCTAssertEqual(last, .close)
    }

    func testSmootherDoesNotEnterPerfectBelowEnterThreshold() {
        var smoother = MatchSmoother()
        for i in 0..<30 {
            XCTAssertEqual(smoother.update(fakeResult(score: 0.84)).state, .close, "frame \(i)")
        }
        var last = MatchState.close
        for _ in 0..<30 { last = smoother.update(fakeResult(score: 0.95)).state }
        XCTAssertEqual(last, .perfect)
    }

    func testSmootherCloseHysteresis() {
        var smoother = MatchSmoother()
        XCTAssertEqual(smoother.update(fakeResult(score: 0.70)).state, .close)
        // Between closeExit (0.55) and closeEnter (0.60): stays close.
        for i in 0..<30 {
            XCTAssertEqual(smoother.update(fakeResult(score: 0.57)).state, .close, "frame \(i)")
        }
        // From far, the same score does not re-enter close.
        var fresh = MatchSmoother()
        XCTAssertEqual(fresh.update(fakeResult(score: 0.30)).state, .far)
        for i in 0..<30 {
            XCTAssertEqual(fresh.update(fakeResult(score: 0.57)).state, .far, "frame \(i)")
        }
    }

    func testRawMatcherWouldFlipButSmootherDoesNot() {
        // Sanity: the raw thresholds alone would flicker at these scores.
        XCTAssertEqual(PoseMatcher.state(forScore: 0.86, verdict: .ok), .perfect)
        XCTAssertEqual(PoseMatcher.state(forScore: 0.84, verdict: .ok), .close)
        var smoother = MatchSmoother()
        _ = smoother.update(fakeResult(score: 0.86))
        for i in 0..<20 {
            let score = i.isMultiple(of: 2) ? 0.84 : 0.86
            XCTAssertEqual(smoother.update(fakeResult(score: score)).state, .perfect, "frame \(i)")
        }
    }

    func testSmootherDropsToNoneOnlyAfterConsecutiveMisses() {
        var smoother = MatchSmoother()
        _ = smoother.update(fakeResult(score: 0.95))
        // One missed frame is tolerated.
        XCTAssertEqual(smoother.update(noneResult).state, .perfect)
        // Recovering resets the miss counter.
        XCTAssertEqual(smoother.update(fakeResult(score: 0.95)).state, .perfect)
        XCTAssertEqual(smoother.update(noneResult).state, .perfect)
        XCTAssertEqual(smoother.update(fakeResult(score: 0.95)).state, .perfect)
        // Two consecutive misses → none.
        XCTAssertEqual(smoother.update(noneResult).state, .perfect)
        let dropped = smoother.update(noneResult)
        XCTAssertEqual(dropped.state, .none)
        XCTAssertEqual(dropped.guidance.kind, .notDetected)
        // After dropping, smoothing restarts from the next frame's raw score.
        let back = smoother.update(fakeResult(score: 0.5))
        XCTAssertEqual(back.score, 0.5, accuracy: 0.0001)
    }

    func testSmootherCapsStateWhenSmoothedSizeIsTooSmall() {
        var smoother = MatchSmoother()
        let out = smoother.update(fakeResult(score: 1.0, sizeRatio: 0.3))
        XCTAssertEqual(out.state, .far)
    }

    func testSmootherDebouncesHintChanges() {
        var smoother = MatchSmoother()
        let left = PoseGuidance.shifting(dx: -0.2, dy: 0)
        let right = PoseGuidance.shifting(dx: 0.2, dy: 0)
        XCTAssertEqual(smoother.update(fakeResult(score: 0.9, guidance: left)).guidance.hint, GuidanceText.shiftLeft)
        // A single-frame blip does not change the hint.
        XCTAssertEqual(smoother.update(fakeResult(score: 0.9, guidance: right)).guidance.hint, GuidanceText.shiftLeft)
        XCTAssertEqual(smoother.update(fakeResult(score: 0.9, guidance: left)).guidance.hint, GuidanceText.shiftLeft)
        // Persisting for 2 frames does.
        XCTAssertEqual(smoother.update(fakeResult(score: 0.9, guidance: right)).guidance.hint, GuidanceText.shiftLeft)
        XCTAssertEqual(smoother.update(fakeResult(score: 0.9, guidance: right)).guidance.hint, GuidanceText.shiftRight)
    }

    func testSmootherHoldHintDependsOnSmoothedState() {
        var smoother = MatchSmoother()
        let close = smoother.update(fakeResult(score: 0.7, guidance: .hold))
        XCTAssertEqual(close.guidance.kind, .hold)
        XCTAssertEqual(close.guidance.hint, GuidanceText.holdSteady)
        var other = MatchSmoother()
        XCTAssertEqual(other.update(fakeResult(score: 0.95, guidance: .hold)).guidance.hint, GuidanceText.hold)
    }

    func testSmootherResetClearsHistory() {
        var smoother = MatchSmoother()
        _ = smoother.update(fakeResult(score: 1.0))
        smoother.reset()
        let out = smoother.update(fakeResult(score: 0.2))
        XCTAssertEqual(out.score, 0.2, accuracy: 0.0001)
        XCTAssertEqual(out.state, .far)
    }

    func testSmootherWithRealMatcherOutput() {
        var smoother = MatchSmoother()
        let ref = PoseSnapshot.standing()
        _ = smoother.update(PoseMatcher.match(live: ref, reference: ref))
        let out = smoother.update(PoseMatcher.match(live: ref, reference: ref))
        XCTAssertEqual(out.state, .perfect)
        XCTAssertEqual(out.percent, 100)
        XCTAssertEqual(out.guidance.kind, .hold)
    }

    // MARK: Badge label

    func testLabelShowsRealPercent() {
        XCTAssertEqual(MatchState.close.label(percent: 82), "82% khớp")
        XCTAssertEqual(MatchState.perfect.label(percent: 100), "100% khớp")
        XCTAssertEqual(MatchState.far.label(percent: 140), "100% khớp")
        XCTAssertEqual(MatchState.none.label(percent: 50), "Không nhận diện")
        XCTAssertEqual(MatchState.far.label(percent: nil), MatchState.far.config.label)
    }

    // MARK: Skeleton

    func testSkeletonBonesConnectDistinctJointsAndCoverAllJoints() {
        XCTAssertEqual(PoseSkeleton.bones.count, 14)
        var used = Set<PoseJoint>()
        for (a, b) in PoseSkeleton.bones {
            XCTAssertNotEqual(a, b)
            used.insert(a)
            used.insert(b)
        }
        XCTAssertEqual(used, Set(PoseJoint.allCases))
    }

    // MARK: Hint text

    func testHintsAreVietnamese() {
        XCTAssertEqual(GuidanceText.adjust(.leftAnkle, .extend), "Bước chân trái rộng hơn")
        XCTAssertEqual(GuidanceText.adjust(.leftWrist, .lower), "Hạ tay trái xuống")
        XCTAssertEqual(GuidanceText.jointName(.rightKnee), "đầu gối phải")
        XCTAssertEqual(GuidanceText.shift(dx: 0, dy: -0.2), GuidanceText.shiftUp)
    }
}
