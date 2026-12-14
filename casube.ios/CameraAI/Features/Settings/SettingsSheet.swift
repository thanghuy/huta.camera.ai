import SwiftUI
import UIKit

/// "Cài đặt" bottom sheet. Holds the language picker
/// (Theo hệ thống / Tiếng Việt / English), styled like the other sheets.
struct SettingsSheet: View {
    @AppStorage(AppLanguage.storageKey) private var language: AppLanguage = .system
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHeader(title: L10n.Settings.title) { dismiss() }

            Text(L10n.Settings.languageSection)
                .textStyle(.eyebrow)
                .foregroundStyle(AppColor.Text.secondary)
                .padding(.horizontal, AppLayout.Sheet.horizontal)
                .padding(.top, AppLayout.Settings.sectionTop)
                .padding(.bottom, AppLayout.Settings.sectionBottom)

            VStack(spacing: 0) {
                ForEach(AppLanguage.allCases) { option in
                    if option != AppLanguage.allCases.first {
                        Rectangle()
                            .fill(AppColor.Border.subtle)
                            .frame(height: Sizes.Stroke.hairline)
                            .padding(.leading, AppLayout.Settings.rowHorizontal)
                    }
                    row(option)
                }
            }
            .background(AppColor.Control.row, in: RoundedRectangle(cornerRadius: Radius.row, style: .continuous))
            .padding(.horizontal, AppLayout.Settings.groupHorizontal)

            Text(L10n.Settings.restartNote)
                .textStyle(.micro)
                .foregroundStyle(AppColor.Text.tertiary)
                .padding(.horizontal, AppLayout.Sheet.horizontal)
                .padding(.top, AppLayout.Settings.noteTop)

            Spacer(minLength: 0)
        }
        .sheetChrome(detent: .medium)
        .preferredColorScheme(.dark)
    }

    private func row(_ option: AppLanguage) -> some View {
        let isSelected = language == option
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            // Write the bundle override first so `.system` resolves against the
            // device languages when the root re-renders.
            option.applyToBundle()
            withAnimation(Motion.fade) { language = option }
        } label: {
            HStack(spacing: Spacing.s12) {
                VStack(alignment: .leading, spacing: Spacing.s2) {
                    if option == .system {
                        Text(L10n.Settings.followSystem)
                            .textStyle(.body)
                            .foregroundStyle(AppColor.Text.primary)
                        Text(verbatim: AppLanguage.systemResolved().nativeName)
                            .textStyle(.micro)
                            .foregroundStyle(AppColor.Text.secondary)
                    } else {
                        Text(verbatim: option.nativeName)
                            .textStyle(.body)
                            .foregroundStyle(AppColor.Text.primary)
                    }
                }
                Spacer()
                Image(systemName: Icon.checkmark)
                    .iconStyle(.menuCheck)
                    .foregroundStyle(AppColor.Accent.base)
                    .opacity(isSelected ? 1 : 0)
            }
            .padding(.horizontal, AppLayout.Settings.rowHorizontal)
            .padding(.vertical, AppLayout.Settings.rowVertical)
            .frame(minHeight: Sizes.menuItem)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#if DEBUG
#Preview {
    AppColor.Surface.viewfinder.sheet(isPresented: .constant(true)) { SettingsSheet() }
}
#endif
