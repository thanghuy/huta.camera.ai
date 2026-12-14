import SwiftUI

/// 50pt round button beside the shutter (gallery, flip camera).
/// `action == nil` disables it.
struct CameraSideButton<Content: View>: View {
    let label: LocalizedStringKey
    let action: (() -> Void)?
    @ViewBuilder var content: Content

    var body: some View {
        Button {
            action?()
        } label: {
            content
                .frame(width: Sizes.sideButton, height: Sizes.sideButton)
                .clipShape(Circle())
                .glassSurface(in: Circle(), fallback: AppColor.Control.fillStrong)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
        .accessibilityLabel(Text(label))
    }
}
