import SwiftUI

/// Shutter: conic ring colored by match state around a white disc.
/// Pulses when the match is perfect.
struct ShutterButton: View {
    var state: MatchState
    var action: () -> Void
    @State private var pulsing = false

    var body: some View {
        let config = state.config
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Gradients.shutterRing(color: config.color, light: config.light))
                    .frame(width: Sizes.Shutter.outer, height: Sizes.Shutter.outer)
                Circle()
                    .fill(AppColor.Surface.light)
                    .frame(width: Sizes.Shutter.inner, height: Sizes.Shutter.inner)
            }
            .opacity(pulsing ? Opacity.dimmed : 1)
        }
        .buttonStyle(.plain)
        .animation(Motion.state, value: state)
        .onChange(of: state == .perfect, initial: true) { _, isPerfect in
            if isPerfect {
                withAnimation(Motion.pulse) { pulsing = true }
            } else {
                withAnimation(Motion.fade) { pulsing = false }
            }
        }
    }
}
