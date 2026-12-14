import SwiftUI

/// The ratio pill ("4:3 ⌄") of the top bar: a system pull-down `Menu` holding a `Picker`
/// of 4:3 / 16:9 / 1:1. The system draws the checkmark on the current ratio and closes
/// the menu when one is picked; the preview box and guide frame animate to it.
struct AspectRatioMenu: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Menu {
            Picker(L10n.Camera.Menu.aspectRatio, selection: $store.aspectRatio) {
                ForEach(AspectRatio.allCases) { ratio in
                    Text(verbatim: ratio.rawValue).tag(ratio)
                }
            }
            .pickerStyle(.inline)
        } label: {
            CameraPillFace(foreground: AppColor.Accent.base) {
                Text(verbatim: store.aspectRatio.rawValue)
                Image(systemName: Icon.chevronDown)
                    .iconStyle(.chevron)
            }
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuOrder(.fixed)
        .accessibilityLabel(Text(L10n.Camera.A11y.aspectRatio(store.aspectRatio.rawValue)))
    }
}
