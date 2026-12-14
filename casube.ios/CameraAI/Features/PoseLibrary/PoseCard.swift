import SwiftUI

/// One pose card: yellow-gradient thumb + silhouette, name, "category · difficulty".
struct PoseCard: View {
    var pose: ReferencePose
    var isSelected: Bool
    var onSelect: () -> Void

    var body: some View {
        let cardShape = RoundedRectangle(cornerRadius: Radius.card)
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                ZStack {
                    Gradients.cardThumb
                    Gradients.cardThumbShade
                    SilhouetteFigure(color: AppColor.Brand.ink, lineWidth: Sizes.Silhouette.cardLineWidth)
                        .frame(width: Sizes.Silhouette.card.width, height: Sizes.Silhouette.card.height)
                }
                .frame(height: Sizes.poseCardThumbHeight)
                .clipShape(RoundedRectangle(cornerRadius: Radius.thumbnail))

                Text(pose.name)
                    .textStyle(.callout)
                    .foregroundStyle(AppColor.Foreground.primary)

                Text(L10n.PoseLibrary.cardSubtitle(category: pose.category.label, difficulty: pose.difficulty.label))
                    .textStyle(.caption)
                    .foregroundStyle(AppColor.Foreground.secondary)
            }
            .padding(.vertical, Spacing.xl)
            .padding(.horizontal, Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                AnyShapeStyle(isSelected ? Gradients.cardSelected : Gradients.cardIdle),
                in: cardShape
            )
            .overlay {
                cardShape.strokeBorder(
                    isSelected ? AppColor.Border.selected : Color.clear,
                    lineWidth: Sizes.Stroke.regular
                )
            }
        }
        .buttonStyle(.plain)
    }
}
