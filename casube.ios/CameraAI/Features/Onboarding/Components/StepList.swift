import SwiftUI

/// Onboarding page 1: "01 Chọn kiểu chụp · 02 Căn vào khung · 03 Tự động chụp",
/// three columns under a hairline.
struct StepList: View {
    private static let steps = [
        L10n.Onboarding.Intro.stepPickMode,
        L10n.Onboarding.Intro.stepAlign,
        L10n.Onboarding.Intro.stepAutoCapture,
    ]

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.s12) {
            ForEach(Self.steps.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: Spacing.s4) {
                    Text(verbatim: L10n.Onboarding.stepNumber(index + 1))
                        .textStyle(.eyebrow)
                        .foregroundStyle(AppColor.Accent.base)
                        .accessibilityHidden(true)
                    Text(Self.steps[index])
                        .textStyle(.nav)
                        .foregroundStyle(AppColor.Text.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.top, Spacing.s16)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(AppColor.Border.subtle)
                .frame(height: Sizes.Stroke.hairline)
        }
    }
}
