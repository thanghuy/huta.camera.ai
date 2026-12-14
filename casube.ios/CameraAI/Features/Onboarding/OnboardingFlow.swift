import SwiftUI

/// Three onboarding pages (intro, shot modes, auto capture) in a swipeable pager with
/// a shared header (progress dots + "Bỏ qua") and footer (primary button).
/// Finishing or skipping calls `onFinish`; `RootView` then shows the permission
/// screen (or the camera, if access was already granted).
struct OnboardingFlow: View {
    enum Page: Int, CaseIterable, Identifiable {
        case intro, modes, autoCapture

        var id: Int { rawValue }
        var isLast: Bool { self == Page.allCases.last }
        var next: Page? { Page(rawValue: rawValue + 1) }
    }

    let onFinish: () -> Void

    @Environment(CameraStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page: Page

    init(startPage: Page = .intro, onFinish: @escaping () -> Void) {
        _page = State(initialValue: startPage)
        self.onFinish = onFinish
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            TabView(selection: $page) {
                ForEach(Page.allCases) { page in
                    FillingScrollView {
                        content(for: page)
                    }
                    .tag(page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            footer
        }
        .background(AppColor.Surface.base.ignoresSafeArea())
    }

    // MARK: - Chrome

    private var header: some View {
        HStack {
            ProgressDots(current: page.rawValue, total: Page.allCases.count)
            Spacer()
            if !page.isLast {
                Button(L10n.Onboarding.skip, action: onFinish)
                    .buttonStyle(.textLink)
            }
        }
        .frame(height: Sizes.touchTarget)
        .padding(.horizontal, AppLayout.Screen.gutter)
    }

    private var footer: some View {
        VStack(spacing: Spacing.s12) {
            PrimaryButton(title: page.isLast ? L10n.Onboarding.start : L10n.Onboarding.next, showsArrow: true) {
                advance()
            }
            if page == .intro {
                HStack(spacing: Spacing.s6) {
                    Image(systemName: Icon.camera)
                        .iconStyle(.pill)
                        .accessibilityHidden(true)
                    Text(L10n.Onboarding.Intro.footnote)
                        .textStyle(.micro)
                }
                .foregroundStyle(AppColor.Text.tertiary)
            }
        }
        .padding(.horizontal, AppLayout.Screen.gutter)
        .padding(.top, Spacing.s28)
        .padding(.bottom, Spacing.s8)
    }

    private func advance() {
        guard let next = page.next else { return onFinish() }
        withAnimation(Motion.resolve(Motion.frame, reduceMotion: reduceMotion)) {
            page = next
        }
    }

    // MARK: - Pages

    @ViewBuilder
    private func content(for page: Page) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: Spacing.s8)
            illustration(for: page)
            Spacer(minLength: Spacing.s8)
            heading(for: page)
                .padding(.horizontal, AppLayout.Screen.text)
                .padding(.top, Spacing.s12)
            if page == .intro {
                StepList()
                    .padding(.horizontal, AppLayout.Screen.text)
                    .padding(.top, Spacing.s24)
            }
        }
    }

    @ViewBuilder
    private func illustration(for page: Page) -> some View {
        switch page {
        case .intro:
            MiniViewfinder()
        case .modes:
            VStack(spacing: Spacing.s8) {
                ForEach(ShotMode.allCases) { mode in
                    ModeRow(mode: mode, isSelected: store.shotMode == mode) {
                        store.shotMode = mode
                    }
                }
            }
            .padding(.horizontal, AppLayout.Screen.sheet)
        case .autoCapture:
            VStack(spacing: Spacing.s8) {
                StatusRowSample(state: .far, percent: Self.samplePercentFar, direction: .closer)
                StatusRowSample(state: .close, percent: Self.samplePercentClose, direction: .right)
                StatusRowSample(state: .perfect)
                HStack(spacing: Spacing.s8) {
                    FeatureTile(title: L10n.Onboarding.AutoCapture.featureVoice, systemName: Icon.voice)
                    FeatureTile(title: L10n.Onboarding.AutoCapture.featureTimer, systemName: Icon.timer)
                    FeatureTile(title: L10n.Onboarding.AutoCapture.featureAutoNote) { AutoBadge() }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Spacing.s10)
            }
            .padding(.horizontal, AppLayout.Screen.sheet)
        }
    }

    private func heading(for page: Page) -> HeadingBlock {
        switch page {
        case .intro:
            HeadingBlock(
                eyebrow: Eyebrow(verbatim: L10n.Onboarding.brand),
                title: L10n.Onboarding.Intro.title,
                message: L10n.Onboarding.Intro.body
            )
        case .modes:
            HeadingBlock(
                eyebrow: Eyebrow(L10n.Onboarding.Modes.eyebrow),
                title: L10n.Onboarding.Modes.title,
                message: L10n.Onboarding.Modes.body
            )
        case .autoCapture:
            HeadingBlock(
                eyebrow: Eyebrow(L10n.Onboarding.AutoCapture.eyebrow),
                title: L10n.Onboarding.AutoCapture.title,
                message: L10n.Onboarding.AutoCapture.body
            )
        }
    }

    /// Sample percentages on page 3 (design values; illustrative, not live).
    private static let samplePercentFar = 35
    private static let samplePercentClose = 78
}

#if DEBUG
#Preview {
    OnboardingFlow {}
        .environment(CameraStore())
}

#Preview("Modes") {
    OnboardingFlow(startPage: .modes) {}
        .environment(CameraStore())
}

#Preview("Auto capture") {
    OnboardingFlow(startPage: .autoCapture) {}
        .environment(CameraStore())
}
#endif
