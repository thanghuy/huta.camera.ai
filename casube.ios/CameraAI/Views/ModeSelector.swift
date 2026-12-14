import SwiftUI

/// Bottom mode chips (CHỤP NGƯỜI / CHỤP CẬN / CHỤP NHÓM) + pose-library button.
struct ModeSelector: View {
    @Binding var mode: CameraMode
    var openLibrary: () -> Void

    var body: some View {
        HStack(spacing: Spacing.sm) {
            ForEach(CameraMode.allCases) { m in
                let isSelected = mode == m
                Button {
                    mode = m
                } label: {
                    Text(m.label)
                        .textStyle(.labelCaps)
                        .lineLimit(1)
                        .foregroundStyle(isSelected ? AppColor.Foreground.onPrimary : AppColor.Foreground.onDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.lg)
                        .background(isSelected ? AppColor.Surface.selected : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }

            Button(action: openLibrary) {
                Image(systemName: Icon.poseLibrary)
                    .iconStyle(.toolbar)
                    .foregroundStyle(AppColor.Foreground.accent)
                    .frame(width: Sizes.libraryButton, height: Sizes.libraryButton)
                    .background(Gradients.glass, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }
}
