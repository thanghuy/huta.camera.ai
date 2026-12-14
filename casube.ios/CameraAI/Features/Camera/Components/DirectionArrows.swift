import SwiftUI

/// Directional guide arrows inside the viewfinder.
/// - `.edges` (none/far): four arrows at the frame edges.
/// - `.side` (close): one pulsing right-pointing arrow at the left edge
///   ("Dịch chuyển sang phải một chút").
struct DirectionArrows: View {
    var state: MatchState
    @State private var pulsing = false

    private let vInset = AppLayout.Viewfinder.arrowVerticalInset
    private let hInset = AppLayout.Viewfinder.arrowHorizontalInset

    var body: some View {
        let config = state.config
        ZStack {
            switch config.arrows {
            case .edges:
                GeometryReader { geo in
                    arrow(config.color)
                        .position(x: geo.size.width / 2, y: vInset)
                    arrow(config.color)
                        .rotationEffect(.degrees(90))
                        .position(x: hInset, y: geo.size.height / 2)
                    arrow(config.color)
                        .rotationEffect(.degrees(-90))
                        .position(x: geo.size.width - hInset, y: geo.size.height / 2)
                    arrow(config.color)
                        .rotationEffect(.degrees(180))
                        .position(x: geo.size.width / 2, y: geo.size.height - vInset)
                }
            case .side:
                GeometryReader { geo in
                    Image(systemName: Icon.arrowRight)
                        .iconStyle(.guide)
                        .foregroundStyle(config.color)
                        .opacity(pulsing ? Opacity.dimmed : 1)
                        .position(x: hInset, y: geo.size.height / 2)
                        .onAppear {
                            withAnimation(Motion.pulse) { pulsing = true }
                        }
                        .onDisappear { pulsing = false }
                }
            case .none:
                EmptyView()
            }
        }
        .allowsHitTesting(false)
    }

    private func arrow(_ color: Color) -> some View {
        Image(systemName: Icon.arrowLeft)
            .iconStyle(.guide)
            .foregroundStyle(color)
    }
}
