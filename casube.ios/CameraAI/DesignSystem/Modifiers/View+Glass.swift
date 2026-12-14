import SwiftUI

extension View {
    /// Liquid Glass behind a control (iOS 26+), reacting to touch; a solid `fallback`
    /// fill in the same shape before that.
    @ViewBuilder
    func glassSurface(in shape: some Shape, tint: Color? = nil, fallback: Color) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.tint(tint).interactive(), in: shape)
        } else {
            background(fallback, in: shape)
        }
    }

    /// The system glass button style (`.glassProminent` when selected); the bordered
    /// styles before iOS 26. Colour it with `.tint`.
    @ViewBuilder
    func glassButtonStyle(isProminent: Bool) -> some View {
        if #available(iOS 26.0, *) {
            if isProminent {
                buttonStyle(.glassProminent)
            } else {
                buttonStyle(.glass)
            }
        } else if isProminent {
            buttonStyle(.borderedProminent)
        } else {
            buttonStyle(.bordered)
        }
    }
}
