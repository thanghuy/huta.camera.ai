import SwiftUI

/// The "AUTO" capsule shown as the glyph of the auto-capture tile.
struct AutoBadge: View {
    var body: some View {
        Text(verbatim: L10n.auto)
            .textStyle(.eyebrow)
            .foregroundStyle(AppColor.Accent.on)
            .padding(.vertical, Spacing.s2)
            .padding(.horizontal, Spacing.s6)
            .background(AppColor.Accent.base, in: Capsule())
    }
}
