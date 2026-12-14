import SwiftUI

extension View {
    /// Applies a named `TextStyle` (font, tracking, line spacing).
    func textStyle(_ style: TextStyle) -> some View {
        font(style.font)
            .kerning(style.tracking)
            .lineSpacing(style.lineSpacing)
    }

    /// Applies a named `IconStyle` to an SF Symbol image.
    func iconStyle(_ style: IconStyle) -> some View {
        font(style.font)
    }

    /// Applies a named `Elevation` drop shadow.
    func elevation(_ elevation: Elevation) -> some View {
        shadow(color: elevation.color, radius: elevation.radius, x: elevation.x, y: elevation.y)
    }

    /// Shared bottom-sheet chrome: light surface, detent, corner radius.
    func sheetChrome() -> some View {
        padding(.bottom, AppLayout.Sheet.bottom)
            .background(AppColor.Surface.light)
            .presentationDetents([.fraction(AppLayout.Sheet.detent)])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(Radius.sheet)
    }
}
