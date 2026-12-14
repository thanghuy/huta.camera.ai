import SwiftUI

/// Onboarding page 2: one selectable shot mode — thumbnail, name, description.
/// Selected: accent tint, accent inset ring, accent name.
struct ModeRow: View {
    let mode: ShotMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        Button(action: action) {
            HStack(spacing: Spacing.s12) {
                ModeThumbnail(mode: mode, size: Sizes.Thumbnail.list, cornerRadius: Radius.listThumbnail)
                VStack(alignment: .leading, spacing: Spacing.s2) {
                    Text(mode.label)
                        .textStyle(.button)
                        .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.primary)
                    Text(mode.detail)
                        .textStyle(.caption)
                        .foregroundStyle(AppColor.Text.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(Spacing.s8)
            .background(isSelected ? AppColor.Accent.tint : AppColor.Control.row, in: shape)
            .overlay {
                shape
                    .strokeBorder(AppColor.Accent.base, lineWidth: Sizes.Stroke.regular)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
