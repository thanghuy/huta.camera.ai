import SwiftUI

/// The photo just taken (design "Xem lại" / "Đã lưu"). Nothing is saved until
/// "LƯU ẢNH" (D2); a failed save shows a system `.alert` and keeps the photo here.
/// Closing (×, "CHỤP LẠI", "CHỤP TIẾP") goes back to the camera; the photo stays as the
/// gallery thumbnail and reopens in the same state (Q6).
struct ReviewScreen: View {
    @Binding var photo: CapturedPhoto
    let onClose: () -> Void

    @State private var failure: SaveFailure?
    @State private var isSaving = false

    init(photo: Binding<CapturedPhoto>, failure: SaveFailure? = nil, onClose: @escaping () -> Void) {
        _photo = photo
        _failure = State(initialValue: failure)
        self.onClose = onClose
    }

    var body: some View {
        VStack(spacing: 0) {
            ReviewHeader(photo: photo, onClose: onClose)

            picture
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            ReviewActions(
                photo: photo,
                isSaving: isSaving,
                onRetake: onClose,
                onSave: save,
                onTakeAnother: onClose
            )
        }
        .background(AppColor.Surface.viewfinder.ignoresSafeArea())
        .alert(alertTitle, isPresented: isAlertPresented, presenting: failure) { failure in
            Button(L10n.SaveError.later, role: .cancel, action: dismissError)
            Button(primaryTitle(for: failure)) { handlePrimary(failure) }
                .keyboardShortcut(.defaultAction)
        } message: { failure in
            Text(alertMessage(for: failure))
        }
        .animation(Motion.fade, value: photo.isSaved)
        .animation(Motion.fade, value: failure)
        .sensoryFeedback(.success, trigger: photo.isSaved) { _, isSaved in isSaved }
        .sensoryFeedback(.error, trigger: failure) { _, failure in failure != nil }
        .tint(AppColor.Accent.base)
        .preferredColorScheme(.dark)
    }

    private var picture: some View {
        Image(uiImage: photo.image)
            .resizable()
            .scaledToFit()
            .accessibilityLabel(Text(L10n.Review.title))
            .overlay(alignment: .top) {
                if photo.isSaved {
                    SavedPill()
                        .padding(.top, AppLayout.Review.photoInset)
                        .transition(.opacity)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if let percent = photo.framedPercent {
                    ReviewMatchPill(percent: percent)
                        .padding(AppLayout.Review.photoInset)
                }
            }
    }

    // MARK: - Save error alert

    /// `.other` has no alert (haptic only).
    private var isAlertPresented: Binding<Bool> {
        Binding(
            get: { failure != nil && failure != .other },
            set: { if !$0 { failure = nil } }
        )
    }

    private var alertTitle: LocalizedStringKey {
        failure == .notAuthorized ? L10n.SaveError.authTitle : L10n.SaveError.storageTitle
    }

    private func alertMessage(for failure: SaveFailure) -> LocalizedStringKey {
        failure == .notAuthorized ? L10n.SaveError.authBody : L10n.SaveError.storageBody
    }

    private func primaryTitle(for failure: SaveFailure) -> LocalizedStringKey {
        failure == .notAuthorized ? L10n.SaveError.openSettings : L10n.SaveError.retry
    }

    // MARK: - Saving

    private func save() {
        guard !isSaving, !photo.isSaved else { return }
        isSaving = true
        failure = nil
        let image = photo.image
        Task { @MainActor in
            defer { isSaving = false }
            do {
                try await PhotoSaver.save(image)
                photo.isSaved = true
            } catch {
                failure = SaveErrorClassifier.classify(error)
            }
        }
    }

    private func handlePrimary(_ failure: SaveFailure) {
        dismissError()
        switch failure {
        case .storageFull: save()
        case .notAuthorized: CameraPermission.openSettings()
        case .other: break
        }
    }

    private func dismissError() {
        failure = nil
    }
}

#if DEBUG
#Preview("Unsaved") {
    @Previewable @State var photo = CapturedPhoto.sample(ratio: .r4_3)
    ReviewScreen(photo: $photo) {}
}

#Preview("Saved") {
    @Previewable @State var photo = CapturedPhoto.sample(ratio: .r4_3, isSaved: true)
    ReviewScreen(photo: $photo) {}
}

#Preview("Storage full") {
    @Previewable @State var photo = CapturedPhoto.sample(ratio: .r16_9)
    ReviewScreen(photo: $photo, failure: .storageFull) {}
}
#endif
