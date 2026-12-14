import SwiftUI
import UIKit

/// "Cài đặt" bottom sheet. Currently holds the language picker
/// (Theo hệ thống / Tiếng Việt / English). Dark surface + yellow accent to match
/// the camera chrome.
struct SettingsSheet: View {
    @AppStorage(AppLanguage.storageKey) private var language: AppLanguage = .system
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(0.22))
                .frame(width: 36, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
                .padding(.bottom, 4)

            HStack {
                Text("Cài đặt")
                    .font(AppFont.medium(18))
                    .foregroundStyle(.white)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.white.opacity(0.12), in: Circle())
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Đóng"))
            }
            .padding(.leading, 20)
            .padding(.trailing, 8)
            .padding(.top, 4)

            Text("NGÔN NGỮ")
                .font(AppFont.medium(12))
                .kerning(1.0)
                .foregroundStyle(Tokens.muted)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 8)

            VStack(spacing: 0) {
                ForEach(Array(AppLanguage.allCases.enumerated()), id: \.element) { index, option in
                    if index > 0 {
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .frame(height: 1)
                            .padding(.leading, 16)
                    }
                    row(option)
                }
            }
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 16)

            Text("Lời nhắc quyền của iOS (camera, ảnh) sẽ đổi ngôn ngữ sau khi mở lại ứng dụng.")
                .font(AppFont.regular(12))
                .foregroundStyle(Tokens.muted)
                .padding(.horizontal, 20)
                .padding(.top, 10)

            Spacer(minLength: 0)
        }
        .background(Tokens.menuBackground.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .presentationDetents([.medium])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(24)
    }

    private func row(_ option: AppLanguage) -> some View {
        let isSelected = language == option
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            // Write the bundle override first so `.system` resolves against the
            // device languages when the root re-renders.
            option.applyToBundle()
            withAnimation(.easeOut(duration: 0.15)) { language = option }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    if option == .system {
                        Text("Theo hệ thống")
                            .font(AppFont.medium(15))
                            .foregroundStyle(.white)
                        Text(verbatim: AppLanguage.systemResolved().nativeName)
                            .font(AppFont.regular(12))
                            .foregroundStyle(Tokens.muted)
                    } else {
                        Text(verbatim: option.nativeName)
                            .font(AppFont.medium(15))
                            .foregroundStyle(.white)
                    }
                }
                Spacer()
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Tokens.yellow)
                    .opacity(isSelected ? 1 : 0)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    Color.black.sheet(isPresented: .constant(true)) { SettingsSheet() }
}
