import Foundation

/// Login state machine — UI only in sample v1.
/// NO network calls happen here. Phase 2 wires each step to TDLib:
///   credentials -> setTdlibParameters(api_id, api_hash)
///   phone       -> setAuthenticationPhoneNumber
///   otp         -> checkAuthenticationCode
///   password    -> checkAuthenticationPassword (2FA, if enabled)
@MainActor
final class AuthViewModel: ObservableObject {
    enum Step: Equatable {
        case credentials
        case phone
        case otp
        case done
    }

    @Published var step: Step = .credentials
    @Published var apiID: String = ""
    @Published var apiHash: String = ""
    @Published var phoneNumber: String = "+91 "
    @Published var otpCode: String = ""
    @Published var errorMessage: String?

    var credentialsValid: Bool {
        !apiID.trimmingCharacters(in: .whitespaces).isEmpty
            && Int(apiID.trimmingCharacters(in: .whitespaces)) != nil
            && apiHash.trimmingCharacters(in: .whitespaces).count >= 16
    }

    var phoneValid: Bool {
        phoneNumber.filter(\.isNumber).count >= 10
    }

    var otpValid: Bool {
        otpCode.filter(\.isNumber).count >= 5
    }

    /// Saves credentials to Keychain (on-device only) and advances.
    func submitCredentials() {
        guard credentialsValid else {
            errorMessage = "api_id must be a number and api_hash looks too short."
            return
        }
        KeychainStore.save(apiID.trimmingCharacters(in: .whitespaces), for: "api_id")
        KeychainStore.save(apiHash.trimmingCharacters(in: .whitespaces), for: "api_hash")
        apiHash = "" // do not keep it in memory/UI longer than needed
        errorMessage = nil
        step = .phone
    }

    /// Sample v1: no code is actually requested or sent.
    func submitPhone() {
        guard phoneValid else {
            errorMessage = "Enter the full number with country code."
            return
        }
        errorMessage = nil
        step = .otp
    }

    /// Sample v1: any 5+ digit code completes the demo flow.
    func submitOTP() {
        guard otpValid else {
            errorMessage = "Enter the code from Telegram."
            return
        }
        errorMessage = nil
        step = .done
    }

    func back() {
        errorMessage = nil
        switch step {
        case .phone: step = .credentials
        case .otp: step = .phone
        default: break
        }
    }
}
