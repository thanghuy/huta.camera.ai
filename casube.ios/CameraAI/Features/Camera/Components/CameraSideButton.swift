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
                .background(AppColor.Control.fillStrong)
                .clipShape(Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
        .accessibilityLabel(Text(label))
    }
}
