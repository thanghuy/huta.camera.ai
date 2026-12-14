import SwiftUI

/// Card in the middle of the preview while a countdown runs: "TỰ ĐỘNG CHỤP SAU" /
/// "HẸN GIỜ · CHỤP SAU", the seconds in a green ring, and "HUỶ". A light tap of haptics
/// marks each second.
struct CountdownOverlay: View {
    let kind: CaptureFlow.CountdownKind
    let secondsLeft: Int
    let onCancel: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: AppLayout.Countdown.gap) {
            Text(title)
                .textStyle(.eyebrow)
                .foregroundStyle(AppColor.Text.primary)

            Text(verbatim: "\(secondsLeft)")
                .textStyle(.countdown)
                .monospacedDigit()
                .foregroundStyle(AppColor.Text.primary)
                .contentTransition(reduceMotion ? .opacity : .numericText(countsDown: true))
                .animation(Motion.fade, value: secondsLeft)
                .frame(width: Sizes.countdownRing, height: Sizes.countdownRing)
                .background(AppColor.Overlay.countdownFill, in: Circle())
                .overlay {
                    Circle().strokeBorder(MatchState.perfect.color, lineWidth: Sizes.Stroke.countdown)
                }
                .accessibilityAddTraits(.updatesFrequently)

            Button(action: onCancel) {
                Text(L10n.Camera.Countdown.cancel)
                    .textStyle(.nav)
                    .foregroundStyle(AppColor.Text.primary)
                    .padding(.horizontal, AppLayout.Countdown.cancelHorizontal)
                    .frame(minHeight: Sizes.touchTarget)
                    .overlay {
                        Capsule().strokeBorder(AppColor.Border.strong, lineWidth: Sizes.Stroke.hairline)
                    }
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, AppLayout.Countdown.cardVertical)
        .padding(.horizontal, AppLayout.Countdown.cardHorizontal)
        .background(AppColor.Surface.overlay, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .sensoryFeedback(.impact(weight: .light), trigger: secondsLeft)
        .accessibilityElement(children: .contain)
    }

    private var title: LocalizedStringKey {
        switch kind {
        case .auto: L10n.Camera.Countdown.auto
        case .timer: L10n.Camera.Countdown.timer
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.s24) {
        CountdownOverlay(kind: .auto, secondsLeft: 3) {}
        CountdownOverlay(kind: .timer, secondsLeft: 10) {}
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(AppColor.Surface.viewfinder)
}
#endif
