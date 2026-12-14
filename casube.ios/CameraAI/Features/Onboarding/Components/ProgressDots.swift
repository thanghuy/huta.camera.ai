import SwiftUI

/// Onboarding page indicator: the current page is a wide accent bar, the others short
/// translucent bars. Read by VoiceOver as "Bước n trên 3".
struct ProgressDots: View {
    /// 0-based.
    let current: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Spacing.s6) {
            ForEach(0..<total, id: \.self) { index in
                let isCurrent = index == current
                RoundedRectangle(cornerRadius: Radius.progressDot, style: .continuous)
                    .fill(isCurrent ? AppColor.Accent.base : AppColor.Border.strong)
                    .frame(
                        width: isCurrent ? Sizes.ProgressDot.activeWidth : Sizes.ProgressDot.inactiveWidth,
                        height: Sizes.ProgressDot.size
                    )
            }
        }
        .animation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion), value: current)
        .accessibilityElement()
        .accessibilityLabel(Text(L10n.Onboarding.step(current + 1, of: total)))
    }
}
