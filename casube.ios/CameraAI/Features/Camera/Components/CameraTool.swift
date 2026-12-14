import SwiftUI

/// One of the camera's tools: flash, timer, "…" or the AUTO pill. The portrait top bar
/// lays them out in a row, the landscape tool column in a column.
struct CameraTool: View {
    enum Kind {
        case flash
        case timer
        case more
        case autoCapture
    }

    let kind: Kind

    @Environment(CameraStore.self) private var store

    init(_ kind: Kind) {
        self.kind = kind
    }

    var body: some View {
        switch kind {
        case .flash: flashButton
        case .timer: timerButton
        case .more: moreButton
        case .autoCapture: autoPill
        }
    }

    private var flashButton: some View {
        let isOn = store.preferences.flash
        return IconCircleButton(
            systemName: isOn ? Icon.flashOn : Icon.flashOff,
            label: L10n.Camera.A11y.flash,
            tint: flashTint(isOn: isOn)
        ) {
            store.preferences.flash.toggle()
        }
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Accent when on; amber while low light suggests turning it on.
    private func flashTint(isOn: Bool) -> Color {
        if isOn { return AppColor.Accent.base }
        return store.displayMatchState == .lowlight ? AppColor.Warning.lowlight : AppColor.Text.primary
    }

    private var timerButton: some View {
        let timer = store.preferences.timer
        return IconCircleButton(
            systemName: Icon.timer,
            label: L10n.Camera.A11y.timer,
            tint: timer == .off ? AppColor.Text.primary : AppColor.Accent.base
        ) {
            store.preferences.timer = timer.next
        } badge: {
            if timer != .off { TimerBadge(seconds: timer.seconds) }
        }
        .accessibilityValue(timer == .off ? Text(verbatim: "") : Text(L10n.Camera.timerBadge(timer.seconds)))
    }

    private var moreButton: some View {
        let isOpen = store.openMenu == .more
        return IconCircleButton(
            systemName: Icon.more,
            label: L10n.Camera.A11y.more,
            fill: isOpen ? AppColor.Control.fillActive : AppColor.Control.fill
        ) {
            withAnimation(Motion.fade) { store.toggleMenu(.more) }
        }
    }

    private var autoPill: some View {
        let isOn = store.preferences.autoCapture
        return CameraPill(isOn: isOn) {
            store.preferences.autoCapture.toggle()
        } label: {
            Text(verbatim: L10n.auto)
        }
        .accessibilityLabel(Text(L10n.Camera.A11y.autoCapture))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
