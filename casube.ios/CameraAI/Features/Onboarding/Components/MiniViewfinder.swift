import SwiftUI

/// Onboarding page 1 illustration: a small viewfinder card with the full-body guide
/// frame cycling far (red) → close (white) → perfect (green + glow), a silhouette
/// inside, and a sample status pill. Reduce Motion: static, matched.
struct MiniViewfinder: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let phases: [MatchState] = [.far, .close, .perfect, .close]
    private let frame = ShotMode.fullBody.guideFrame(for: .r4_3)

    var body: some View {
        Group {
            if Motion.loops(reduceMotion: reduceMotion) {
                PhaseAnimator(Self.phases) { state in
                    card(state)
                } animation: { _ in
                    Motion.demo
                }
            } else {
                card(.perfect)
            }
        }
        .frame(width: Sizes.demoCard.width, height: Sizes.demoCard.height)
        .clipShape(cardShape)
        .overlay(cardShape.strokeBorder(AppColor.Border.card, lineWidth: Sizes.Stroke.hairline))
        .elevation(.card)
        .overlay(alignment: .top) {
            StatusPill(state: .perfect, hint: L10n.Onboarding.Intro.sampleHint)
                .padding(.top, Spacing.s12)
        }
        .accessibilityHidden(true)
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
    }

    private func card(_ state: MatchState) -> some View {
        GeometryReader { geometry in
            let rect = frame.rect(in: geometry.size)
            ZStack {
                AppColor.Surface.preview
                GridLinesShape()
                    .stroke(AppColor.Border.subtle, lineWidth: Sizes.Stroke.hairline)
                GuideCutoutShape(frame: frame.rect)
                    .fill(AppColor.Overlay.viewfinderMask, style: FillStyle(eoFill: true))
                SilhouetteShape()
                    .fill(AppColor.figure)
                    .padding(.top, Spacing.s16)
                    .padding(.bottom, Spacing.s6)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
                GuideFrameOutline(state: state)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
            }
        }
    }
}

#if DEBUG
#Preview {
    MiniViewfinder()
        .padding(AppLayout.Screen.gutter)
        .background(AppColor.Surface.base)
}
#endif
