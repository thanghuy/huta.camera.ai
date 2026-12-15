import SwiftUI

/// Optional eyebrow + display headline + paragraph: the text block of the onboarding pages
/// (leading) and the permission screens (centered).
struct HeadingBlock: View {
    var eyebrow: Eyebrow?
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    var alignment: HorizontalAlignment = .leading

    var body: some View {
        VStack(alignment: alignment, spacing: AppLayout.Screen.headingGap) {
            if let eyebrow { eyebrow }
            Text(title)
                .textStyle(.displayL)
                .foregroundStyle(AppColor.Text.primary)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .textStyle(.body)
                .foregroundStyle(AppColor.Text.secondary)
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
    }
}
