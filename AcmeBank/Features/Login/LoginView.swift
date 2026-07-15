import SwiftUI

/// The Login screen.
///
/// Renders the Acme Bank login form: Okta branding header, hexagon logo,
/// username + password fields, Keep Signed In toggle, Sign In button,
/// and an inline error banner.
///
/// All mutable state lives in `LoginViewModel`; this view contains zero
/// business logic.  Navigation is driven by the `onSignIn` closure injected
/// at the call site and forwarded to the ViewModel.
struct LoginView: View {

    @StateObject private var viewModel: LoginViewModel

    /// Creates a `LoginView` with the given sign-in handler.
    ///
    /// - Parameter onSignIn: Called when the user taps **Sign in** with valid
    ///   credentials.  Arguments: `(username, password, keepSignedIn)`.
    init(onSignIn: @escaping (String, String, Bool) -> Void = { _, _, _ in }) {
        let vm = LoginViewModel()
        vm.onSignIn = onSignIn
        _viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        ZStack {
            Color.acmeBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Okta branding header
                OktaBrandingHeader()

                Divider()

                ScrollView {
                    VStack(spacing: 24) {

                        // MARK: - Logo
                        logoSection

                        // MARK: - Title + subtitle
                        VStack(spacing: 4) {
                            Text("Acme Bank")
                                .font(.title.bold())
                                .foregroundStyle(Color(.label))

                            Text("Sign in to your account")
                                .font(.subheadline)
                                .foregroundStyle(Color(.secondaryLabel))
                        }

                        // MARK: - Form
                        formSection

                        // MARK: - Error banner
                        ErrorBannerView(message: viewModel.errorMessage)
                            .padding(.horizontal)

                        // MARK: - Sign In button
                        signInButton

                        Spacer(minLength: 32)
                    }
                    .padding(.top, 32)
                }
                .ignoresSafeArea(.keyboard)
            }
        }
        .navigationBarHidden(true)
        // Footer pinned to the bottom of the safe area
        .safeAreaInset(edge: .bottom) {
            OktaBrandingFooter()
        }
    }

    // MARK: - Logo section

    private var logoSection: some View {
        ZStack {
            HexagonShape()
                .fill(Color.acmeNavy)
                .frame(width: 72, height: 72)

            Text("A")
                .font(.title.bold())
                .foregroundStyle(Color.acmeSurface)
        }
        .accessibilityLabel("Acme Bank logo")
    }

    // MARK: - Form section

    private var formSection: some View {
        VStack(spacing: 16) {

            // Username field
            VStack(alignment: .leading, spacing: 4) {
                Text("Username")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(.label))

                TextField("name@acmebank.com", text: $viewModel.username)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .padding()
                    .background(Color.acmeSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator))
                    )
                    .accessibilityIdentifier("usernameField")
            }

            // Password field
            VStack(alignment: .leading, spacing: 4) {
                Text("Password")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(.label))

                HStack {
                    Group {
                        if viewModel.isPasswordVisible {
                            TextField("Enter your password", text: $viewModel.password)
                                .accessibilityIdentifier("passwordField")
                        } else {
                            SecureField("Enter your password", text: $viewModel.password)
                                .accessibilityIdentifier("passwordField")
                        }
                    }
                    .textContentType(.password)

                    Button {
                        viewModel.isPasswordVisible.toggle()
                    } label: {
                        Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                            .foregroundStyle(Color(.secondaryLabel))
                    }
                    .accessibilityLabel(viewModel.isPasswordVisible ? "Hide password" : "Show password")
                    .accessibilityIdentifier(viewModel.isPasswordVisible ? "hidePasswordButton" : "showPasswordButton")
                    .frame(minWidth: 44, minHeight: 44)
                }
                .padding()
                .background(Color.acmeSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(.separator))
                )
            }

            // Keep Signed In toggle
            HStack(spacing: 8) {
                Toggle("", isOn: $viewModel.keepSignedIn)
                    .labelsHidden()
                    .accessibilityIdentifier("keepSignedInToggle")

                Text("Keep me signed in")
                    .font(.subheadline)
                    .foregroundStyle(Color(.label))

                Spacer()
            }
            .padding(.horizontal, 2)
        }
        .padding(.horizontal)
    }

    // MARK: - Sign In button

    private var signInButton: some View {
        Button {
            viewModel.signIn()
        } label: {
            Text("Sign in")
                .font(.headline)
                .foregroundStyle(Color.acmeSurface)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    viewModel.canSignIn ? Color.acmeNavy : Color(.systemGray3)
                )
                .cornerRadius(10)
        }
        .disabled(!viewModel.canSignIn)
        .padding(.horizontal)
        .accessibilityIdentifier("signInButton")
    }
}

#Preview {
    LoginView()
}
