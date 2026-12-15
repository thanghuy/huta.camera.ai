import SwiftUI

/// "Cài đặt" sheet built from standard SwiftUI: `NavigationStack` + `Form` + inline `Picker`,
/// system toolbar close button, system grabber and detents.
struct SettingsSheet: View {
    @AppStorage(AppLanguage.storageKey) private var language: AppLanguage = .system
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(L10n.Settings.language, selection: selection) {
                        ForEach(AppLanguage.allCases) { option in
                            label(for: option).tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text(L10n.Settings.language)
                } footer: {
                    Text(L10n.Settings.restartNote)
                }
            }
            .navigationTitle(L10n.Settings.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Label(L10n.Common.close, systemImage: Icon.close)
                    }
                }
            }
        }
        .tint(AppColor.Accent.base)
        .sensoryFeedback(.selection, trigger: language)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }

    /// Writes the bundle override first so `.system` resolves against the device
    /// languages when the root re-renders.
    private var selection: Binding<AppLanguage> {
        Binding(
            get: { language },
            set: { option in
                option.applyToBundle()
                withAnimation(Motion.fade) { language = option }
            }
        )
    }

    @ViewBuilder
    private func label(for option: AppLanguage) -> some View {
        if option == .system {
            VStack(alignment: .leading) {
                Text(L10n.Settings.followSystem)
                Text(verbatim: AppLanguage.systemResolved().nativeName)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } else {
            Text(verbatim: option.nativeName)
        }
    }
}

#if DEBUG
#Preview {
    AppColor.Surface.viewfinder.sheet(isPresented: .constant(true)) { SettingsSheet() }
}
#endif
