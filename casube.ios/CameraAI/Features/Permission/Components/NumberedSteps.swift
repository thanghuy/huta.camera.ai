import SwiftUI

/// "1 Mở Cài đặt · 2 Chọn Camera.AI · 3 Bật Camera" — numbered instructions in a
/// translucent card (denied screen).
struct NumberedSteps: View {
    let steps: [LocalizedStringKey]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s10) {
            ForEach(steps.indices, id: \.self) { index in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.s12) {
                    Text(index + 1, format: .number)
                        .foregroundStyle(AppColor.Accent.base)
                        .accessibilityHidden(true)
                    Text(steps[index])
                        .foregroundStyle(AppColor.Text.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .textStyle(.button)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.s16)
        .background(AppColor.Control.row, in: RoundedRectangle(cornerRadius: Radius.row, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
