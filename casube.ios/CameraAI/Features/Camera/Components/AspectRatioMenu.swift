import SwiftUI

/// The ratio pill ("4:3 ⌄") of the top bar: a system pull-down `Menu` holding a `Picker`
/// of 4:3 / 16:9 / 1:1. The system draws the checkmark on the current ratio and closes
/// the menu when one is picked; the preview box and guide frame animate to it.
struct AspectRatioMenu: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        // As in `MoreMenu`: our own face, a clear menu over it.
        face
            .accessibilityHidden(true)
            .overlay { menu }
    }

    private var face: some View {
        CameraPillFace(foreground: AppColor.Accent.base) {
            Text(verbatim: store.aspectRatio.rawValue)
            Image(systemName: Icon.chevronDown)
                .iconStyle(.chevron)
        }
    }

    private var menu: some View {
        @Bindable var store = store
        return Menu {
            Picker(L10n.Camera.Menu.aspectRatio, selection: $store.aspectRatio) {
                ForEach(AspectRatio.allCases) { ratio in
                    Text(verbatim: ratio.rawValue).tag(ratio)
                }
            }
            .pickerStyle(.inline)
        } label: {
            Color.clear
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuOrder(.fixed)
        .accessibilityLabel(Text(L10n.Camera.A11y.aspectRatio(store.aspectRatio.rawValue)))
    }
}
