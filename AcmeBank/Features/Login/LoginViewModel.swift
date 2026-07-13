import Foundation
import Combine

/// View model for the Login screen.
///
/// Holds all mutable login-form state and exposes a `signIn()` entry point
/// that forwards to the injected `onSignIn` closure when the form is valid.
/// The closure is wired by the Coordinator once Okta auth is integrated.
final class LoginViewModel: ObservableObject {

    // MARK: - Published state

    @Published var username: String = ""
    @Published var password: String = ""
    @Published var isPasswordVisible: Bool = false
    @Published var errorMessage: String?
    @Published var keepSignedIn: Bool = false

    // MARK: - Computed

    /// `true` only when both username and password contain at least one character.
    var canSignIn: Bool {
        !username.isEmpty && !password.isEmpty
    }

    // MARK: - Injected closure

    /// Invoked by `signIn()` when `canSignIn` is `true`.
    /// Arguments: `(username, password, keepSignedIn)`.
    var onSignIn: ((String, String, Bool) -> Void)?

    // MARK: - Actions

    /// Attempts sign-in.  No-ops if `canSignIn` is `false`.
    func signIn() {
        guard canSignIn else { return }
        onSignIn?(username, password, keepSignedIn)
    }
}
