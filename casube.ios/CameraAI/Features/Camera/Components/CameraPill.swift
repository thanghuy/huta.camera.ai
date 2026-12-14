import SwiftUI

/// A top-bar capsule button (the AUTO pill). The look lives in `CameraPillFace`.
struct CameraPill<Label: View>: View {
    var isOn = false
    var foreground: Color = AppColor.Text.primary
    let action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button(action: action) {
            CameraPillFace(isOn: isOn, foreground: foreground) { label }
        }
        .buttonStyle(.plain)
    }
}
