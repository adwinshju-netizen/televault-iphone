import SwiftUI

struct OnboardingView: View {
    @StateObject private var auth = AuthViewModel()
    var onFinish: () -> Void
    var onSkipDemo: () -> Void

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    warningCard
                    stepCard
                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(Theme.danger)
                    }
                    Button("Skip — explore demo first") { onSkipDemo() }
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "externaldrive.fill")
                .font(.system(size: 40))
                .foregroundStyle(Theme.accent)
            Text("TeleVault")
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.textPrimary)
            Text("Your Telegram, as a drive on iPhone.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Text("SAMPLE V1 — login is UI only. Nothing connects to Telegram yet.")
                .font(.caption.bold())
                .foregroundStyle(Theme.warning)
        }
    }

    private var warningCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Theme.warning)
            Text("Use a secondary Telegram account and test files only. "
                 + "Heavy storage use can limit or ban an account, and "
                 + "\"1 PB free\" is not guaranteed by Telegram.")
                .font(.footnote)
                .foregroundStyle(Theme.textPrimary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    @ViewBuilder
    private var stepCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            switch auth.step {
            case .credentials: credentialsStep
            case .phone: phoneStep
            case .otp: otpStep
            case .done: doneStep
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var credentialsStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step 1 — Telegram API keys")
                .font(.headline).foregroundStyle(Theme.textPrimary)
            Text("Create them free at my.telegram.org → API development tools. "
                 + "Type them here only — never share them in chat. "
                 + "They are stored in this iPhone's Keychain.")
                .font(.footnote).foregroundStyle(Theme.textSecondary)
            field("api_id (number)", text: $auth.apiID, keyboard: .numberPad)
            SecureField("api_hash", text: $auth.apiHash)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            primaryButton("Save & continue", enabled: auth.credentialsValid) {
                auth.submitCredentials()
            }
        }
    }

    private var phoneStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step 2 — Phone number")
                .font(.headline).foregroundStyle(Theme.textPrimary)
            Text("Secondary account number, with country code. "
                 + "Sample v1 sends no code.")
                .font(.footnote).foregroundStyle(Theme.textSecondary)
            field("Phone number", text: $auth.phoneNumber, keyboard: .phonePad)
            primaryButton("Send code (demo)", enabled: auth.phoneValid) {
                auth.submitPhone()
            }
            backButton
        }
    }

    private var otpStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step 3 — Login code")
                .font(.headline).foregroundStyle(Theme.textPrimary)
            Text("In Phase 2 this is the code Telegram sends to the account. "
                 + "For this sample, type any 5 digits.")
                .font(.footnote).foregroundStyle(Theme.textSecondary)
            field("Code", text: $auth.otpCode, keyboard: .numberPad)
            primaryButton("Verify (demo)", enabled: auth.otpValid) {
                auth.submitOTP()
            }
            backButton
        }
    }

    private var doneStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Demo login complete", systemImage: "checkmark.circle.fill")
                .font(.headline).foregroundStyle(Theme.success)
            Text("Real Telegram login arrives in Phase 2 (TDLib). "
                 + "Your api keys are saved in the Keychain on this phone.")
                .font(.footnote).foregroundStyle(Theme.textSecondary)
            primaryButton("Open TeleVault", enabled: true) { onFinish() }
        }
    }

    private func field(_ title: String, text: Binding<String>,
                       keyboard: UIKeyboardType) -> some View {
        TextField(title, text: text)
            .textFieldStyle(.roundedBorder)
            .keyboardType(keyboard)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
    }

    private func primaryButton(_ title: String, enabled: Bool,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(enabled ? Theme.accent : Theme.accent.opacity(0.35))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .disabled(!enabled)
    }

    private var backButton: some View {
        Button("Back") { auth.back() }
            .font(.subheadline)
            .foregroundStyle(Theme.textSecondary)
    }
}
