import SwiftUI

/// Full-width accent call to action with an optional trailing arrow
/// ("TIẾP TỤC →", "BẮT ĐẦU →", "CHO PHÉP CAMERA").
struct PrimaryButton: View {
    let title: LocalizedStringKey
    var showsArrow = false
    var scale: ButtonScale = .large
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.s8) {
                Text(title)
                if showsArrow {
                    Image(systemName: Icon.next)
                        .iconStyle(.button)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.primary(scale))
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.s12) {
        PrimaryButton(title: L10n.Onboarding.next, showsArrow: true) {}
        PrimaryButton(title: L10n.Permission.allow) {}
        HStack(spacing: AppLayout.Screen.buttonPairGap) {
            Button(L10n.Review.retake) {}.buttonStyle(.secondary)
            Button(L10n.Review.save) {}.buttonStyle(.primary)
        }
        Button(L10n.Permission.later) {}.buttonStyle(.textLink)
    }
    .padding(AppLayout.Screen.gutter)
    .background(AppColor.Surface.base)
}
#endif
