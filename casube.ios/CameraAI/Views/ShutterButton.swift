import SwiftUI

/// 76pt shutter: conic ring colored by match state around a white disc.
/// Pulses when the match is perfect. `progress` (0…1) is the auto-capture hold
/// timer, drawn as a green ring filling clockwise on top of the conic ring.
struct ShutterButton: View {
    var state: MatchState
    var progress: Double = 0
    var action: () -> Void
    @State private var pulsing = false

    private static let outerSize: CGFloat = 76
    private static let discSize: CGFloat = 58

    var body: some View {
        let config = state.config
        let outerSize = Self.outerSize
        let discSize = Self.discSize
        let ringWidth = (outerSize - discSize) / 2
        let clamped = min(max(progress, 0), 1)
        Button(action: action) {
            ZStack {
                ZStack {
                    Circle()
                        .fill(
                            AngularGradient(
                                colors: [config.color, config.light, config.color],
                                center: .center,
                                angle: .degrees(180)
                            )
                        )
                        .frame(width: outerSize, height: outerSize)
                    Circle()
                        .fill(.white)
                        .frame(width: discSize, height: discSize)
                }
                // While the hold timer runs, keep the ring steady so the fill reads clearly.
                .opacity(pulsing && clamped == 0 ? 0.35 : 1)

                if clamped > 0 {
                    // Dark track so the green fill contrasts with the green conic ring.
                    Circle()
                        .stroke(Color.black.opacity(0.45), lineWidth: ringWidth)
                        .frame(width: outerSize - ringWidth, height: outerSize - ringWidth)
                    Circle()
                        .trim(from: 0, to: clamped)
                        .stroke(Tokens.matchPerfect, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: outerSize - ringWidth, height: outerSize - ringWidth)
                }
            }
            .frame(width: outerSize, height: outerSize)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Chụp ảnh")
        .animation(.easeInOut(duration: 0.3), value: state)
        .animation(.linear(duration: 0.15), value: clamped)
        .onChange(of: state == .perfect, initial: true) { _, isPerfect in
            if isPerfect {
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    pulsing = true
                }
            } else {
                withAnimation(.easeInOut(duration: 0.2)) { pulsing = false }
            }
        }
    }
}
