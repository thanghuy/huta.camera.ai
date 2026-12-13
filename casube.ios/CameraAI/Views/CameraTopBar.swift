import SwiftUI

/// Camera top bar: flash (off/on/auto), grid toggle, auto-capture toggle
/// ("Tự chụp") on the left; aspect-ratio button on the right.
struct CameraTopBar: View {
    @Binding var flashMode: FlashMode
    @Binding var isGridVisible: Bool
    @Binding var autoCaptureEnabled: Bool
    @Binding var aspectRatio: AspectRatio
    @Binding var isAspectMenuOpen: Bool

    var body: some View {
        HStack(spacing: 14) {
            Button {
                flashMode = flashMode.next
            } label: {
                Image(systemName: flashMode.systemImage)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(flashMode == .off ? Color.white.opacity(0.75) : Tokens.yellow)
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(flashMode.accessibilityLabel)

            Button {
                isGridVisible.toggle()
            } label: {
                Image(systemName: "grid")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Tokens.yellow)
                    .opacity(isGridVisible ? 1 : 0.4)
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(isGridVisible ? "Ẩn lưới" : "Hiện lưới"))

            Button {
                autoCaptureEnabled.toggle()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Tự chụp")
                        .font(AppFont.medium(12))
                }
                .foregroundStyle(autoCaptureEnabled ? Tokens.ink : Color.white.opacity(0.75))
                .padding(.vertical, 5)
                .padding(.horizontal, 9)
                .background(
                    autoCaptureEnabled ? Tokens.yellow : Color.white.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 8)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(autoCaptureEnabled ? "Tắt tự chụp" : "Bật tự chụp"))

            Spacer()

            AspectRatioButton(aspectRatio: $aspectRatio, isMenuOpen: $isAspectMenuOpen)
        }
        .sensoryFeedback(.selection, trigger: autoCaptureEnabled)
        .sensoryFeedback(.selection, trigger: flashMode)
        .padding(.horizontal, 22)
        .padding(.top, 6)
    }
}

extension FlashMode {
    /// off → on → auto → off
    var next: FlashMode {
        switch self {
        case .off: .on
        case .on: .auto
        case .auto: .off
        }
    }

    var systemImage: String {
        switch self {
        case .off: "bolt.slash"
        case .on: "bolt.fill"
        case .auto: "bolt.badge.automatic"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .off: "Đèn flash: tắt"
        case .on: "Đèn flash: bật"
        case .auto: "Đèn flash: tự động"
        }
    }
}
