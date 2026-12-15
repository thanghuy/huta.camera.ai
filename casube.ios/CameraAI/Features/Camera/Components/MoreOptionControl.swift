import SwiftUI

/// One "…" entry as a control: a `Toggle` for a switch, a `Button` for an action. The same
/// view is the row of the upright menu and of the sideways sheet.
struct MoreOptionControl: View {
    let option: MoreOption
    @Environment(CameraStore.self) private var store

    var body: some View {
        switch option.kind {
        case .toggle(let keyPath):
            Toggle(isOn: Binding(
                get: { store.preferences[keyPath: keyPath] },
                set: { store.preferences[keyPath: keyPath] = $0 }
            )) {
                Label(option.label, systemImage: option.icon)
            }
        case .action:
            Button {
                option.perform(on: store)
            } label: {
                Label(option.label, systemImage: option.icon)
            }
        }
    }
}
