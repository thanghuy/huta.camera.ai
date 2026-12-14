import SwiftUI

/// Frame 01 — logo hero + tagline + CTA "Bắt đầu".
struct OnboardingScreen: View {
    var onStart: () -> Void
    @State private var isSettingsOpen = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Gradients.hero
                SilhouetteFigure(color: AppColor.Brand.ink, lineWidth: Sizes.Silhouette.onboardingLineWidth)
                    .frame(width: Sizes.Silhouette.onboarding.width, height: Sizes.Silhouette.onboarding.height)
                    .opacity(Opacity.heroFigure)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .topTrailing) {
                // Language can be picked before reaching the camera.
                Button { isSettingsOpen = true } label: {
                    Image(systemName: Icon.language)
                        .iconStyle(.toolbar)
                        .foregroundStyle(AppColor.Foreground.primary)
                        .frame(width: Sizes.actionButton, height: Sizes.actionButton)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, AppLayout.Onboarding.languageButtonTrailing)
                .accessibilityLabel(Text(L10n.Onboarding.languageButton))
            }

            VStack(alignment: .leading, spacing: AppLayout.Onboarding.contentSpacing) {
                Text(verbatim: L10n.Onboarding.brand)
                    .textStyle(.eyebrow)
                    .foregroundStyle(AppColor.Foreground.eyebrow)

                Text(L10n.Onboarding.title)
                    .textStyle(.display)
                    .foregroundStyle(AppColor.Foreground.primary)

                Text(L10n.Onboarding.subtitle)
                    .textStyle(.body)
                    .foregroundStyle(AppColor.Foreground.secondary)
                    .padding(.top, Spacing.xxs)

                Button(action: onStart) {
                    Text(L10n.Onboarding.start)
                        .textStyle(.headline)
                        .foregroundStyle(AppColor.Foreground.onInk)
                        .frame(maxWidth: .infinity)
                        .frame(height: Sizes.ctaHeight)
                        .background(Gradients.cta, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, AppLayout.Onboarding.ctaTop)
            }
            .padding(EdgeInsets(
                top: AppLayout.Onboarding.contentTop,
                leading: AppLayout.Onboarding.contentHorizontal,
                bottom: AppLayout.Onboarding.contentBottom,
                trailing: AppLayout.Onboarding.contentHorizontal
            ))
            .background(AppColor.Surface.light)
        }
        .background(AppColor.Surface.light)
        .sheet(isPresented: $isSettingsOpen) {
            SettingsSheet()
        }
    }
}

#Preview {
    OnboardingScreen(onStart: {})
}
