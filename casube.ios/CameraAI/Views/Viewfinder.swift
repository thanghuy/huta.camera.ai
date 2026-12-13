import SwiftUI

/// The viewfinder box: preview content + grid + rule-of-thirds + scanline +
/// match-colored border, brackets, badge, arrows, pose guide, and hint.
/// Everything match-colored keys off the single `state` value; the pose guide,
/// live skeleton, real percent and guidance hint are read from the store.
struct Viewfinder<Preview: View>: View {
    var state: MatchState
    var mode: CameraMode
    var aspectRatio: AspectRatio
    var preview: Preview

    @Environment(CameraStore.self) private var store

    init(
        state: MatchState,
        mode: CameraMode,
        aspectRatio: AspectRatio,
        @ViewBuilder preview: () -> Preview
    ) {
        self.state = state
        self.mode = mode
        self.aspectRatio = aspectRatio
        self.preview = preview()
    }

    var body: some View {
        let config = state.config
        let result = activeResult
        let hint = hintText(config: config, result: result)
        ZStack {
            preview

            if store.isGridVisible {
                gridOverlay
                thirdsOverlay
            }
            Scanline()

            poseGuide(color: config.color, result: result)

            CornerBrackets(color: config.color)
            DirectionArrows(state: state, guidance: result?.guidance)

            VStack {
                MatchBadge(state: state, percent: result?.percent)
                    .padding(.top, 14)
                Spacer()
                Text(hint)
                    .font(AppFont.medium(12))
                    .foregroundStyle(config.color)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .contentTransition(.opacity)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 14)
                    .background(Tokens.pillGradient, in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 24)
                    .padding(.bottom, 14)
                    .animation(.easeInOut(duration: 0.25), value: hint)
            }
        }
        .aspectRatio(aspectRatio.previewRatio, contentMode: .fit)
        .background(Tokens.viewfinderInner)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    config.color,
                    style: StrokeStyle(lineWidth: 2, dash: config.dashedBorder ? [7, 5] : [])
                )
        }
        .animation(.easeInOut(duration: 0.3), value: state)
        .animation(.easeInOut(duration: 0.3), value: aspectRatio)
        .animation(.easeInOut(duration: 0.2), value: store.isGridVisible)
    }

    // MARK: - Match data

    /// Real matcher output, or nil when it must not drive the UI: group mode is
    /// UI-only, and in DEBUG a manual dev-switch override shows the mockup's
    /// canned labels/hints/arrows instead (so the switch still demos all states).
    private var activeResult: PoseMatchResult? {
        guard mode != .nhom else { return nil }
        #if DEBUG
        if store.manualMatchState != nil { return nil }
        #endif
        return store.matchResult
    }

    /// Guidance hint when the matcher has one that fits the displayed state,
    /// else the state's canned hint. A default/empty result carries
    /// `PoseGuidance.none` (notDetected) — that must not override a real
    /// far/close/perfect state, and a stale non-notDetected hint must not show
    /// while nobody is detected.
    private func hintText(config: MatchState.Config, result: PoseMatchResult?) -> String {
        guard let guidance = result?.guidance, !guidance.hint.isEmpty else { return config.hint }
        let guidanceSaysNobody = guidance.kind == .notDetected
        let stateSaysNobody = state == .none
        return guidanceSaysNobody == stateSaysNobody ? guidance.hint : config.hint
    }

    // MARK: - Pose guide

    /// Reference pose to guide toward. Drawn at its TRUE frame coords (0…1 of
    /// the box, y down) — the same coords the matcher and guidance use — so
    /// "move left/right" and the live skeleton line up with the drawing.
    /// In CHỤP CẬN only the upper body is drawn (and matched); it is deliberately
    /// NOT zoomed/cropped, to stay consistent with the matcher's frame coords.
    private var referencePose: PoseSnapshot {
        let reference = store.selectedPose?.keypoints ?? .standing()
        return mode == .can ? reference.upperBody : reference
    }

    @ViewBuilder
    private func poseGuide(color: Color, result: PoseMatchResult?) -> some View {
        if mode == .nhom {
            // Group mode is UI-only: keep the 3 small brand silhouettes.
            HStack(spacing: mode.figureGap) {
                ForEach(0..<mode.figureCount, id: \.self) { _ in
                    SilhouetteFigure(color: color, lineWidth: 4, viewBox: mode.figureViewBox)
                        .frame(width: mode.figureSize.width, height: mode.figureSize.height)
                }
            }
            .opacity(state == .perfect ? 0.18 : 1)
        } else {
            // Reference: thick, semi-transparent "ghost" in the match color,
            // dimmed when perfect. `.id(state)` crossfades the color change
            // (Canvas content itself doesn't interpolate colors).
            SkeletonOverlay(snapshot: referencePose, color: color, lineWidth: 10, jointRadius: 0)
                .opacity(state == .perfect ? 0.18 : 0.5)
                .id(state)
                .transition(.opacity)

            // Live skeleton on top: thin, white, off-joints in red.
            if let live = store.livePose {
                SkeletonOverlay(
                    snapshot: live,
                    color: .white.opacity(0.92),
                    lineWidth: 3,
                    jointErrors: result?.jointErrors ?? [:],
                    jointRadius: 4.5,
                    minConfidence: PoseMatcher.minJointConfidence
                )
                .shadow(color: .black.opacity(0.35), radius: 2)
            }
        }
    }

    // MARK: - Grid

    /// Faint 40pt grid (repeating-linear-gradient in the mockup).
    private var gridOverlay: some View {
        Canvas { context, size in
            let step: CGFloat = 40
            var path = Path()
            var x: CGFloat = step
            while x < size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = step
            while y < size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            context.stroke(path, with: .color(.white.opacity(0.04)), lineWidth: 1)
        }
        .allowsHitTesting(false)
    }

    /// Rule-of-thirds lines.
    private var thirdsOverlay: some View {
        Canvas { context, size in
            var path = Path()
            for f in [1.0 / 3.0, 2.0 / 3.0] {
                path.move(to: CGPoint(x: size.width * f, y: 0))
                path.addLine(to: CGPoint(x: size.width * f, y: size.height))
                path.move(to: CGPoint(x: 0, y: size.height * f))
                path.addLine(to: CGPoint(x: size.width, y: size.height * f))
            }
            context.stroke(path, with: .color(.white.opacity(0.35)), lineWidth: 1)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Previews

/// Store with a selected pose, a slightly-off live skeleton and a fake result.
@MainActor
private func previewStore(poseID: Int?, withLive: Bool) -> CameraStore {
    let store = CameraStore()
    store.selectedPoseID = poseID
    guard withLive else { return store }

    let reference = store.selectedPose?.keypoints ?? .standing()
    var live = reference
    live.points = reference.points.mapValues { CGPoint(x: $0.x + 0.06, y: $0.y + 0.02) }
    live.points[.rightWrist] = CGPoint(x: 0.80, y: 0.45)
    store.livePose = live

    var result = PoseMatchResult(score: 0.78, coverage: 1, sizeRatio: 1, state: .close)
    result.jointErrors = [.rightWrist: 0.9, .rightElbow: 0.6]
    result.guidance = PoseGuidance(kind: .shift(dx: -0.06, dy: 0), hint: "Dịch sang trái một chút")
    store.matchResult = result
    store.matchState = .close
    return store
}

#Preview("Gần khớp — có người") {
    Viewfinder(state: .close, mode: .nguoi, aspectRatio: .r4_3) {
        Tokens.viewfinderInner
    }
    .padding(12)
    .background(Tokens.cameraBackground)
    .environment(previewStore(poseID: 6, withLive: true))
}

#Preview("Chưa có người") {
    Viewfinder(state: .none, mode: .nguoi, aspectRatio: .r4_3) {
        Tokens.viewfinderInner
    }
    .padding(12)
    .background(Tokens.cameraBackground)
    .environment(previewStore(poseID: 2, withLive: false))
}

#Preview("Chụp cận") {
    Viewfinder(state: .far, mode: .can, aspectRatio: .r1_1) {
        Tokens.viewfinderInner
    }
    .padding(12)
    .background(Tokens.cameraBackground)
    .environment(CameraStore())
}

#Preview("Chụp nhóm") {
    Viewfinder(state: .none, mode: .nhom, aspectRatio: .r4_3) {
        Tokens.viewfinderInner
    }
    .padding(12)
    .background(Tokens.cameraBackground)
    .environment(CameraStore())
}
