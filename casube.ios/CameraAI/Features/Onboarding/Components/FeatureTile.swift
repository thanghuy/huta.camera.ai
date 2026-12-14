import SwiftUI

/// Onboarding page 3: a small tile with an accent glyph (or badge) and a short label
/// ("Giọng nói hướng dẫn", "Hẹn giờ 3s / 10s", "AUTO · Tắt để tự bấm máy").
struct FeatureTile<Glyph: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let glyph: Glyph

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s6) {
            glyph
                .accessibilityHidden(true)
            Text(title)
                .textStyle(.control)
                .foregroundStyle(AppColor.Text.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.s12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppColor.Control.row, in: RoundedRectangle(cornerRadius: Radius.row, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

extension FeatureTile where Glyph == FeatureIcon {
    init(title: LocalizedStringKey, systemName: String) {
        self.init(title: title) { FeatureIcon(systemName: systemName) }
    }
}
