import SwiftUI

/// Plain text link ("Bỏ qua", "Để sau", "Xem lại giới thiệu") with a full touch target.
struct TextLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textStyle(.nav)
            .foregroundStyle(configuration.isPressed ? AppColor.Text.primary : AppColor.Text.secondary)
            .frame(minWidth: Sizes.touchTarget, minHeight: Sizes.touchTarget)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == TextLinkStyle {
    static var textLink: TextLinkStyle { TextLinkStyle() }
}
