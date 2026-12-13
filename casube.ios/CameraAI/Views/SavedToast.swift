import SwiftUI

/// Short-lived camera-screen messages.
enum CameraToast: Equatable {
    case saved
    case saveFailed
    case groupComingSoon

    var message: String {
        switch self {
        case .saved: "Đã lưu"
        case .saveFailed: "Không lưu được ảnh — kiểm tra quyền Ảnh"
        case .groupComingSoon: "Chụp nhóm sắp ra mắt"
        }
    }

    var systemImage: String {
        switch self {
        case .saved: "checkmark"
        case .saveFailed: "exclamationmark.triangle.fill"
        case .groupComingSoon: "person.3.fill"
        }
    }
}

/// Small pill toast ("Đã lưu" after a photo is saved, and other notices).
struct SavedToast: View {
    var toast: CameraToast = .saved

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: toast.systemImage)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Tokens.yellow)
            Text(toast.message)
                .font(AppFont.medium(13))
                .foregroundStyle(.white)
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 16)
        .background(Tokens.pillGradient, in: Capsule())
        .transition(.opacity.combined(with: .scale(scale: 0.9)))
    }
}
