import SwiftUI

struct SettingsView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var credentialsSaved = KeychainStore.hasCredentials

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                List {
                    Section("Account (sample v1)") {
                        row("Telegram login", value: "Not connected — Phase 2")
                        row("API keys in Keychain", value: credentialsSaved ? "Saved" : "Not saved")
                        if credentialsSaved {
                            Button("Remove API keys", role: .destructive) {
                                KeychainStore.clearCredentials()
                                credentialsSaved = false
                            }
                        }
                        Button("Show setup again") { hasOnboarded = false }
                            .foregroundStyle(Theme.accent)
                    }
                    .listRowBackground(Theme.card)

                    Section("Files app") {
                        Text("Phase 2 adds TeleVault as a location in the iOS "
                             + "Files app (File Provider extension skeleton is "
                             + "already in this project). The in-app file "
                             + "manager here is the guaranteed surface.")
                            .font(.footnote).foregroundStyle(Theme.textSecondary)
                    }
                    .listRowBackground(Theme.card)

                    Section("Warnings") {
                        warning("Secondary account + test files only. Heavy "
                                + "storage use can limit or ban a Telegram account.")
                        warning("\"1 PB free\" is not guaranteed. Telegram can "
                                + "change limits at any time.")
                        warning("Free Apple ID signing expires in 7 days. "
                                + "Never delete the app to fix expiry — your "
                                + "files stay in Telegram, refresh the signing "
                                + "instead (see README: SideStore / paid route).")
                        warning("Never use enterprise-certificate signing "
                                + "services for this app. They get revoked, "
                                + "and a Telegram-login app must only be "
                                + "signed by you.")
                    }
                    .listRowBackground(Theme.card)

                    Section("About") {
                        row("Version", value: "Sample v1")
                        row("Bundle ID", value: "com.edwin.televault")
                    }
                    .listRowBackground(Theme.card)
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
    }

    private func row(_ title: String, value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.textPrimary)
            Spacer()
            Text(value).foregroundStyle(Theme.textSecondary)
        }
    }

    private func warning(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Theme.warning)
            Text(text).font(.footnote).foregroundStyle(Theme.textPrimary)
        }
    }
}
