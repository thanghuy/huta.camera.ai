import SwiftUI
import UIKit

/// Gallery · shutter · flip. The gallery button shows the last photo of this session and
/// is dimmed until there is one (decision Q6); `onOpenGallery == nil` keeps it inert.
struct ShutterRow: View {
    let state: MatchState
    var isCountingDown = false
    let lastPhoto: UIImage?
    let onOpenGallery: (() -> Void)?
    let onShutter: () -> Void
    let onFlip: () -> Void

    var body: some View {
        HStack(spacing: 0) {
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

            Spacer(minLength: 0)
            ShutterButton(state: state, isCountingDown: isCountingDown, action: onShutter)
            Spacer(minLength: 0)

            CameraSideButton(label: L10n.Camera.A11y.flip, action: onFlip) {
                Image(systemName: Icon.flipCamera)
                    .iconStyle(.sideButton)
                    .foregroundStyle(AppColor.Text.primary)
            }
        }
        .padding(.horizontal, AppLayout.Screen.wide)
        .padding(.top, AppLayout.Camera.shutterRowTop)
        .padding(.bottom, AppLayout.Camera.shutterRowBottom)
    }
}
