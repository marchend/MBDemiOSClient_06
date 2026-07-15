import XCTest

/// XCUITest suite for the `LoginView` UI.
///
/// Covers field interaction, button enable/disable, password visibility
/// toggle, and error-banner visibility.  No real Okta or network calls
/// are made — the `onSignIn` closure in this build is a no-op stub.
final class LoginViewUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-UITestMode", "YES"]
        app.launch()
    }

    override func tearDown() {
        app = nil
        super.tearDown()
    }

    // MARK: - Screen elements exist

    /// Asserts all primary login screen elements are visible on launch.
    func testLoginScreenElements_exist() {
        XCTAssertTrue(
            app.textFields["usernameField"].waitForExistence(timeout: 5),
            "Username text field must be visible"
        )
        XCTAssertTrue(
            app.secureTextFields["passwordField"].waitForExistence(timeout: 5),
            "Password secure field must be visible"
        )
        XCTAssertTrue(
            app.buttons["signInButton"].waitForExistence(timeout: 5),
            "Sign in button must be visible"
        )
        // Okta header — look for the domain label
        XCTAssertTrue(
            app.staticTexts["acmebank.okta.com"].waitForExistence(timeout: 5),
            "Okta branding header domain label must be visible"
        )
        // Footer — look for the "Secured by" label
        XCTAssertTrue(
            app.staticTexts["Secured by"].waitForExistence(timeout: 5),
            "Okta branding footer must be visible"
        )
    }

    // MARK: - Sign In button enable/disable

    /// Sign in button must be disabled when both fields are empty.
    func testSignInButton_disabledWhenFieldsEmpty() {
        let signInButton = app.buttons["signInButton"]
        XCTAssertTrue(signInButton.waitForExistence(timeout: 5))
        XCTAssertFalse(
            signInButton.isEnabled,
            "Sign in button must be disabled when both fields are empty"
        )
    }

    /// Sign in button must become enabled when both fields have text.
    func testSignInButton_enabledWhenBothFieldsFilled() {
        let usernameField = app.textFields["usernameField"]
        let passwordField = app.secureTextFields["passwordField"]
        let signInButton  = app.buttons["signInButton"]

        XCTAssertTrue(usernameField.waitForExistence(timeout: 5))
        XCTAssertTrue(passwordField.waitForExistence(timeout: 5))

        usernameField.tap()
        usernameField.typeText("user@acmebank.com")

        passwordField.tap()
        passwordField.typeText("Password1!")

        XCTAssertTrue(
            signInButton.isEnabled,
            "Sign in button must be enabled when both fields are filled"
        )
    }

    /// Sign in button must stay disabled when only the username field is filled.
    func testSignInButton_disabledWhenOnlyUsernameEntered() {
        let usernameField = app.textFields["usernameField"]
        let signInButton  = app.buttons["signInButton"]

        XCTAssertTrue(usernameField.waitForExistence(timeout: 5))

        usernameField.tap()
        usernameField.typeText("user@acmebank.com")

        XCTAssertFalse(
            signInButton.isEnabled,
            "Sign in button must stay disabled when password is empty"
        )
    }

    // MARK: - Password visibility toggle

    /// Tapping the eye icon reveals the password as plain text; tapping again hides it.
    func testPasswordVisibilityToggle_showsAndHidesPassword() {
        // Password field starts as SecureField
        XCTAssertTrue(
            app.secureTextFields["passwordField"].waitForExistence(timeout: 5),
            "Password must start as a secure field"
        )

        // Tap the show-password button
        let showButton = app.buttons["showPasswordButton"]
        XCTAssertTrue(showButton.waitForExistence(timeout: 5))
        showButton.tap()

        // After toggling it should be a plain TextField
        XCTAssertTrue(
            app.textFields["passwordField"].waitForExistence(timeout: 3),
            "Password must become a plain text field after toggling visibility on"
        )

        // Tap the hide-password button
        let hideButton = app.buttons["hidePasswordButton"]
        XCTAssertTrue(hideButton.waitForExistence(timeout: 5))
        hideButton.tap()

        // After toggling back it should be a SecureField again
        XCTAssertTrue(
            app.secureTextFields["passwordField"].waitForExistence(timeout: 3),
            "Password must revert to a secure field after toggling visibility off"
        )
    }

    // MARK: - Error banner

    /// Error banner must not be visible on launch (no error state initially).
    func testErrorBanner_notVisibleOnLaunch() {
        // The error banner only renders when errorMessage is non-nil.
        // On a fresh launch the ViewModel starts with errorMessage = nil,
        // so no banner text should be present.
        XCTAssertTrue(
            app.buttons["signInButton"].waitForExistence(timeout: 5),
            "Login screen must have loaded"
        )
        XCTAssertFalse(
            app.staticTexts["Invalid username or password."].exists,
            "Error banner must not be shown on launch"
        )
    }
}
