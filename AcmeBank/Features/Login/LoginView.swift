import SwiftUI

/// The Login screen.
///
/// Renders the Acme Bank login form: Okta branding header, hexagon logo,
/// username + password fields, Keep Signed In toggle, Sign In button,
/// and an inline error banner.
///
/// All mutable state lives in `LoginViewModel`; this view contains zero
/// business logic.  Navigation is driven by the `onSignIn` closure injected
/// into the ViewModel by the Coordinator.
struct LoginView: View {

    @StateObject var viewModel: LoginViewModel

    var body: some View {
        ZStack {
            Color.acmeBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Okta branding header
                OktaBrandingHeader()

                ScrollView {
                    VStack(spacing: 24) {

                        // MARK: - Logo
                        logoSection

                        // MARK: - Form
                        formSection

                        // MARK: - Error banner
                        ErrorBannerView(message: viewModel.errorMessage)
                            .padding(.horizontal)

                        // MARK: - Sign In button
                        signInButton

                        Spacer(minLength: 32)

                        // MARK: - Footer
                        OktaBrandingFooter()
                    }
                    .padding(.top, 32)
                }
            }
        }
        .navigationBarHidden(true)
    }

    // MARK: - Logo section

    private var logoSection: some View {
        ZStack {
            HexagonShape()
                .fill(Color.acmeNavy)
                .frame(width: 80, height: 80)

            Text("A")
                .font(.system(size: 36, weight: .bold))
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
                    .font(.acmeCaption)
                    .foregroundStyle(Color.acmeSubtext)

                TextField("Enter your username", text: $viewModel.username)
                    .textContentType(.username)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.acmeSurface)
                    )
                    .accessibilityIdentifier("usernameField")
            }

            // Password field
            VStack(alignment: .leading, spacing: 4) {
                Text("Password")
                    .font(.acmeCaption)
                    .foregroundStyle(Color.acmeSubtext)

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
                            .foregroundStyle(Color.acmeSubtext)
                    }
                    .accessibilityLabel(viewModel.isPasswordVisible ? "Hide password" : "Show password")
                    .frame(minWidth: 44, minHeight: 44)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.acmeSurface)
                )
            }

            // Keep Signed In toggle
            Toggle(isOn: $viewModel.keepSignedIn) {
                Text("Keep me signed in")
                    .font(.acmeBody)
                    .foregroundStyle(Color.acmeText)
            }
            .tint(Color.acmeNavy)
            .accessibilityIdentifier("keepSignedInToggle")
        }
        .padding(.horizontal)
    }

    // MARK: - Sign In button

    private var signInButton: some View {
        Button {
            viewModel.signIn()
        } label: {
            Text("Sign In")
                .font(.acmeHeadline)
                .foregroundStyle(Color.acmeSurface)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(viewModel.canSignIn ? Color.acmeNavy : Color.acmeSubtext)
                )
        }
        .disabled(!viewModel.canSignIn)
        .padding(.horizontal)
        .accessibilityIdentifier("signInButton")
    }
}

#Preview {
    LoginView(viewModel: LoginViewModel())
}
