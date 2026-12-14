import SwiftUI

/// "3s" / "10s" on the timer button's corner.
struct TimerBadge: View {
    let seconds: Int

    var body: some View {
        Text(L10n.Camera.timerBadge(seconds))
            .textStyle(.badge)
            .monospacedDigit()
            .foregroundStyle(AppColor.Accent.on)
            .padding(.horizontal, Spacing.s2)
            .frame(minWidth: Sizes.Badge.minWidth, minHeight: Sizes.Badge.height)
            .background(AppColor.Accent.base, in: Capsule())
            .accessibilityHidden(true)
    }
}
