import SwiftUI

/// The guide frame on the preview: the state-styled outline and the match arrows.
/// `frame` is normalized to the preview. The mask outside the frame is `GuideMask`,
/// a separate layer so the grid can sit between the two.
struct GuideFrameOverlay: View {
    let frame: CGRect
    let state: MatchState
    let direction: MoveDirection?

    var body: some View {
        GeometryReader { geometry in
            let rect = GuideFrame(rect: frame).rect(in: geometry.size)
            ZStack {
                GuideFrameOutline(state: state)
                MatchArrows(arrows: state.arrows(direction: direction), color: state.color)
            }
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
        }
        .allowsHitTesting(false)
    }
}
