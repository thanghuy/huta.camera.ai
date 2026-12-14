import SwiftUI

/// The yellow scanline sweeping down the viewfinder on a loop (`Motion.scanline`).
struct Scanline: View {
    @State private var progress: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let thickness = Sizes.Stroke.regular
            Gradients.scanline
                .frame(height: thickness)
                // Start just above the top edge, end just below the bottom edge.
                .offset(y: -thickness + (geo.size.height + thickness * 2) * progress)
                .opacity(Opacity.scanline)
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(Motion.scanline) {
                progress = 1
            }
        }
    }
}
