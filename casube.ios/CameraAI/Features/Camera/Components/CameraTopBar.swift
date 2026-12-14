import SwiftUI

/// Camera top bar (48pt): flash · timer · "…" on the left, AUTO · aspect ratio on the right.
/// Flash is hidden when the active camera has none (usually the front camera).
struct CameraTopBar: View {
    @Environment(CameraStore.self) private var store

    var body: some View {
        HStack(spacing: 0) {
            if store.capabilities.hasFlash { flashButton }
            timerButton
            moreButton
            Spacer(minLength: 0)
            autoPill
            ratioPill
        }
        .padding(.horizontal, AppLayout.Camera.topBarHorizontal)
        .frame(height: Sizes.topBar)
    }

    // MARK: Left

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

    // MARK: Right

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

    private var ratioPill: some View {
        let isOpen = store.openMenu == .aspectRatio
        return CameraPill(foreground: AppColor.Accent.base) {
            withAnimation(Motion.fade) { store.toggleMenu(.aspectRatio) }
        } label: {
            Text(verbatim: store.aspectRatio.rawValue)
            Image(systemName: Icon.chevronDown)
                .iconStyle(.chevron)
                .rotationEffect(.degrees(isOpen ? 180 : 0))
        }
        .accessibilityLabel(Text(L10n.Camera.A11y.aspectRatio(store.aspectRatio.rawValue)))
    }
}
