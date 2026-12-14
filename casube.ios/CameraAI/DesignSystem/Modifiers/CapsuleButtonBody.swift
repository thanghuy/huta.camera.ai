import SwiftUI

/// Colors of one capsule-button state.
struct CapsuleButtonColors {
    let fill: Color
    let foreground: Color
    /// Outline, or nil for a filled button.
    var stroke: Color? = nil
}

/// Capsule body shared by `PrimaryButtonStyle` and `SecondaryButtonStyle`.
/// A view (not the style) so it can read `isEnabled` and dim when disabled.
struct CapsuleButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let scale: ButtonScale
    let colors: CapsuleButtonColors

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .textStyle(scale.textStyle)
            .foregroundStyle(colors.foreground)
            .lineLimit(1)
            .minimumScaleFactor(ButtonScale.minimumTextScale)
            .padding(.horizontal, scale.horizontalPadding)
            .frame(maxWidth: .infinity, minHeight: scale.height)
            .background(colors.fill, in: Capsule())
            .overlay {
                if let stroke = colors.stroke {
                    Capsule().strokeBorder(stroke, lineWidth: Sizes.Stroke.regular)
                }
            }
            .contentShape(Capsule())
            .opacity(isEnabled ? 1 : Opacity.disabled)
    }
}
