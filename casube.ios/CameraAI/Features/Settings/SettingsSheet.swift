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
                .foregroundStyle(AppColor.Foreground.secondary)
                .padding(.horizontal, AppLayout.Sheet.horizontal)
                .padding(.top, AppLayout.Settings.sectionTop)
                .padding(.bottom, AppLayout.Settings.sectionBottom)

            VStack(spacing: 0) {
                ForEach(AppLanguage.allCases) { option in
                    if option != AppLanguage.allCases.first {
                        Rectangle()
                            .fill(AppColor.Border.hairline)
                            .frame(height: Sizes.Stroke.hairline)
                            .padding(.leading, AppLayout.Settings.rowHorizontal)
                    }
                    row(option)
                }
            }
            .background(AppColor.Surface.chip, in: RoundedRectangle(cornerRadius: Radius.group))
            .padding(.horizontal, AppLayout.Settings.groupHorizontal)

            Text(L10n.Settings.restartNote)
                .textStyle(.footnote)
                .foregroundStyle(AppColor.Foreground.secondary)
                .padding(.horizontal, AppLayout.Sheet.horizontal)
                .padding(.top, AppLayout.Settings.noteTop)

            Spacer(minLength: 0)
        }
        .sheetChrome(detent: .medium)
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
            HStack(spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    if option == .system {
                        Text(L10n.Settings.followSystem)
                            .textStyle(.bodyEmphasis)
                            .foregroundStyle(AppColor.Foreground.primary)
                        Text(verbatim: AppLanguage.systemResolved().nativeName)
                            .textStyle(.footnote)
                            .foregroundStyle(AppColor.Foreground.secondary)
                    } else {
                        Text(verbatim: option.nativeName)
                            .textStyle(.bodyEmphasis)
                            .foregroundStyle(AppColor.Foreground.primary)
                    }
                }
                Spacer()
                Image(systemName: Icon.checkmark)
                    .iconStyle(.button)
                    .foregroundStyle(AppColor.Foreground.primary)
                    .opacity(isSelected ? 1 : 0)
            }
            .padding(.horizontal, AppLayout.Settings.rowHorizontal)
            .padding(.vertical, AppLayout.Settings.rowVertical)
            .frame(minHeight: Sizes.actionButton)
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
