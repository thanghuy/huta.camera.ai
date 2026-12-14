import SwiftUI
import UIKit

/// Gallery · shutter · flip. The gallery button shows the last photo of this session and
/// is dimmed until there is one (decision Q6); `onOpenGallery == nil` keeps it inert.
/// Sideways (`axis: .vertical`) it becomes the right-hand column: flip on top, shutter,
/// gallery below.
struct ShutterRow: View {
    let state: MatchState
    var isCountingDown = false
    var axis: Axis = .horizontal
    let lastPhoto: UIImage?
    let onOpenGallery: (() -> Void)?
    let onShutter: () -> Void
    let onFlip: () -> Void

    var body: some View {
        switch axis {
        case .horizontal:
            HStack(spacing: 0) {
                galleryButton
                Spacer(minLength: 0)
                shutterButton
                Spacer(minLength: 0)
                flipButton
            }
            .padding(.horizontal, AppLayout.Screen.wide)
            .padding(.top, AppLayout.Camera.shutterRowTop)
            .padding(.bottom, AppLayout.Camera.shutterRowBottom)
        case .vertical:
            VStack(spacing: AppLayout.CameraLandscape.shutterGap) {
                flipButton
                shutterButton
                galleryButton
            }
        }
    }

    private var galleryButton: some View {
        CameraSideButton(label: L10n.Camera.A11y.gallery, action: lastPhoto == nil ? nil : onOpenGallery) {
            if let lastPhoto {
                Image(uiImage: lastPhoto)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: Icon.photoLibrary)
                    .iconStyle(.sideButton)
                    .foregroundStyle(AppColor.Text.primary)
            }
        }
        .opacity(lastPhoto == nil ? Opacity.disabled : 1)
    }

    private var shutterButton: some View {
        ShutterButton(state: state, isCountingDown: isCountingDown, action: onShutter)
    }

    private var flipButton: some View {
        CameraSideButton(label: L10n.Camera.A11y.flip, action: onFlip) {
            Image(systemName: Icon.flipCamera)
                .iconStyle(.sideButton)
                .foregroundStyle(AppColor.Text.primary)
        }
    }
}
