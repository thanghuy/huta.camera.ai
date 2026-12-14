import SwiftUI

/// The viewfinder box: preview content + grid + rule-of-thirds + scanline +
/// match-colored border, brackets, badge, arrows, silhouette guide, and hint.
/// Everything match-colored keys off the single `state` value.
struct Viewfinder<Preview: View>: View {
    var state: MatchState
    var mode: CameraMode
    var aspectRatio: AspectRatio
    @ViewBuilder var preview: Preview

    var body: some View {
        let config = state.config
        let frameShape = RoundedRectangle(cornerRadius: Radius.viewfinder)
        ZStack {
            preview

            gridOverlay
            thirdsOverlay
            Scanline()

            // Silhouette guide (1 figure, or 3 small ones in group mode)
            HStack(spacing: mode.figureGap) {
                ForEach(0..<mode.figureCount, id: \.self) { _ in
                    SilhouetteFigure(color: config.color, viewBox: mode.figureViewBox)
                        .frame(width: mode.figureSize.width, height: mode.figureSize.height)
                }
            }
            .opacity(state == .perfect ? Opacity.matchedGuide : 1)

            CornerBrackets(color: config.color)
            DirectionArrows(state: state)

            VStack {
                MatchBadge(state: state)
                    .padding(.top, AppLayout.Viewfinder.chromeInset)
                Spacer()
                Text(config.hint)
                    .textStyle(.label)
                    .foregroundStyle(config.color)
                    .padding(.vertical, Spacing.md)
                    .padding(.horizontal, Spacing.xl)
                    .background(Gradients.pill, in: Capsule())
                    .padding(.bottom, AppLayout.Viewfinder.chromeInset)
            }
        }
        .aspectRatio(aspectRatio.previewRatio, contentMode: .fit)
        .background(AppColor.Surface.viewfinder)
        .clipShape(frameShape)
        .overlay {
            frameShape.strokeBorder(
                config.color,
                style: StrokeStyle(
                    lineWidth: Sizes.Stroke.regular,
                    dash: config.dashedBorder ? Sizes.Stroke.dash : []
                )
            )
        }
        .animation(Motion.state, value: state)
        .animation(Motion.state, value: aspectRatio)
    }

    /// Faint background grid (repeating-linear-gradient in the mockup).
    private var gridOverlay: some View {
        Canvas { context, size in
            let step = Sizes.LegacyViewfinder.gridStep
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
            context.stroke(path, with: .color(AppColor.Overlay.gridLine), lineWidth: Sizes.Stroke.hairline)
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
            context.stroke(path, with: .color(AppColor.Overlay.thirdsLine), lineWidth: Sizes.Stroke.hairline)
        }
        .allowsHitTesting(false)
    }
}
