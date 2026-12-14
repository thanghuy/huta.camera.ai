import SwiftUI

/// Arrows on the guide frame, from `MatchState.arrows(direction:)`:
/// - `.inward` ("come closer"): four arrows just inside the frame, pointing at its edges —
///   fill the frame;
/// - `.single`: one arrow centered on the edge to move toward, bobbing 5pt that way
///   (static with Reduce Motion).
/// Sized to the guide frame rect.
struct MatchArrows: View {
    let arrows: GuideArrows
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch arrows {
            case .none:
                EmptyView()
            case .inward:
                ForEach(Self.edges, id: \.self) { direction in
                    edgeArrow(direction)
                }
            case .single(let direction):
                if Self.edges.contains(direction) {
                    nudgeArrow(direction)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static let edges: [MoveDirection] = [.up, .down, .left, .right]

    private func edgeArrow(_ direction: MoveDirection) -> some View {
        Image(systemName: Self.icon(direction))
            .iconStyle(.guide)
            .foregroundStyle(color)
            .padding(AppLayout.Camera.arrowInset)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: Self.alignment(direction))
    }

    private func nudgeArrow(_ direction: MoveDirection) -> some View {
        let arrow = Image(systemName: Self.icon(direction))
            .iconStyle(.guideNudge)
            .foregroundStyle(color)
            .elevation(.arrow)
        return Group {
            if Motion.loops(reduceMotion: reduceMotion) {
                arrow.phaseAnimator([false, true]) { view, out in
                    view.offset(out ? Self.nudge(direction) : .zero)
                } animation: { _ in
                    Motion.nudge
                }
            } else {
                arrow
            }
        }
        // Centered on the edge: half outside the frame.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: Self.alignment(direction))
        .offset(Self.edgeOffset(direction))
    }

    /// Moves an edge-aligned arrow half its size outward so it straddles the border.
    private static func edgeOffset(_ direction: MoveDirection) -> CGSize {
        let half = IconStyle.guideNudge.size / 2
        switch direction {
        case .up: return CGSize(width: 0, height: -half)
        case .down: return CGSize(width: 0, height: half)
        case .left: return CGSize(width: -half, height: 0)
        case .right: return CGSize(width: half, height: 0)
        case .closer, .back: return .zero
        }
    }

    private static func nudge(_ direction: MoveDirection) -> CGSize {
        let distance = Sizes.Viewfinder.nudge
        switch direction {
        case .up: return CGSize(width: 0, height: -distance)
        case .down: return CGSize(width: 0, height: distance)
        case .left: return CGSize(width: -distance, height: 0)
        case .right: return CGSize(width: distance, height: 0)
        case .closer, .back: return .zero
        }
    }

    private static func alignment(_ direction: MoveDirection) -> Alignment {
        switch direction {
        case .up: .top
        case .down: .bottom
        case .left: .leading
        case .right: .trailing
        case .closer, .back: .center
        }
    }

    private static func icon(_ direction: MoveDirection) -> String {
        switch direction {
        case .up: Icon.arrowUp
        case .down: Icon.arrowDown
        case .left: Icon.arrowLeft
        case .right: Icon.arrowRight
        case .closer: Icon.moveCloser
        case .back: Icon.moveBack
        }
    }
}
