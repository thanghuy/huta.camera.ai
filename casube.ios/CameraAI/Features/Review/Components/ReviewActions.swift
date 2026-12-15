import SwiftUI

/// The button pair under the photo and its note.
/// Unsaved: "CHỤP LẠI" + "LƯU ẢNH". Saved: "CHIA SẺ" + "CHỤP TIẾP".
struct ReviewActions: View {
    let photo: CapturedPhoto
    var isSaving = false
    let onRetake: () -> Void
    let onSave: () -> Void
    let onTakeAnother: () -> Void

    var body: some View {
        VStack(spacing: AppLayout.Review.actionsGap) {
            pair
            // The "Saved to Photos" pill on the photo already says it is saved, so the note
            // only shows before saving; it keeps its room so the buttons don't move.
            Text(L10n.Review.saveNote)
                .textStyle(.caption)
                .foregroundStyle(AppColor.Text.tertiary)
                .multilineTextAlignment(.center)
                .opacity(photo.isSaved ? 0 : 1)
                .accessibilityHidden(photo.isSaved)
        }
        .padding(.horizontal, AppLayout.Screen.gutter)
        .padding(.top, AppLayout.Review.actionsTop)
    }

    private var pair: some View {
        GeometryReader { proxy in
            let gap = AppLayout.Review.actionsGap
            let unit = (proxy.size.width - gap) / (1 + AppLayout.Review.accentWidthRatio)
            HStack(spacing: gap) {
                outlineButton.frame(width: unit)
                accentButton.frame(width: unit * AppLayout.Review.accentWidthRatio)
            }
        }
        .frame(height: Sizes.Button.large)
    }

    @ViewBuilder
    private var outlineButton: some View {
        if photo.isSaved {
            PhotoShareLink(photo: photo) {
                HStack(spacing: Spacing.s8) {
                    Image(systemName: Icon.share)
                        .iconStyle(.feature)
                        .accessibilityHidden(true)
                    Text(L10n.Review.share)
                }
            }
            .buttonStyle(.secondary)
        } else {
            Button(L10n.Review.retake, action: onRetake)
                .buttonStyle(.secondary)
        }
    }

    @ViewBuilder
    private var accentButton: some View {
        if photo.isSaved {
            Button(L10n.Review.takeAnother, action: onTakeAnother)
                .buttonStyle(.primary)
        } else {
            Button(L10n.Review.save, action: onSave)
                .buttonStyle(.primary)
                .disabled(isSaving)
        }
    }
}
