import SwiftUI

/// The guide frame's outline, styled by match state: color, width (3 when matched),
/// dashed while nobody is detected, a green glow ring once matched.
/// Size and place it with the frame rect; animate state changes at the call site.
struct GuideFrameOutline: View {
    let state: MatchState

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.guideFrame, style: .continuous)
    }

    var body: some View {
        shape
            .strokeBorder(
                state.color,
                style: StrokeStyle(lineWidth: state.frameLineWidth, dash: state.isFrameDashed ? Sizes.Stroke.dash : [])
            )
            .background {
                // CSS `box-shadow: 0 0 0 4px` — a ring just outside the border.
                shape
                    .inset(by: -Sizes.Stroke.glow / 2)
                    .stroke(AppColor.Match.perfectGlow, lineWidth: Sizes.Stroke.glow)
                    .opacity(state.hasFrameGlow ? 1 : 0)
            }
            .accessibilityHidden(true)
    }
}
