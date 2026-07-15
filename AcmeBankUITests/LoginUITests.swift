import XCTest

/// XCUITest for the Login critical-user-flow.
///
/// Exercises the full rendered login screen:
///   - Fill username + password → tap Sign In → assert navigation
///   - Sign In button disabled when fields are empty
///   - Password visibility toggle
///
/// The app is launched with `-UITestMode YES` so the app substitutes
/// mock dependencies (no real Okta / network involved).
final class LoginUITests: XCTestCase {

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

    // MARK: - Happy path

    /// Filling both fields and tapping Sign In should navigate away from the login screen.
    func test_login_withValidCredentials_navigatesToHome() {
        let usernameField = app.textFields["usernameField"]
        let passwordField = app.secureTextFields["passwordField"]
        let signInButton  = app.buttons["signInButton"]

        XCTAssertTrue(usernameField.waitForExistence(timeout: 5), "Username field must exist")
        XCTAssertTrue(passwordField.waitForExistence(timeout: 5), "Password field must exist")

        usernameField.tap()
        usernameField.typeText("user@example.com")

        passwordField.tap()
        passwordField.typeText("Password1!")

        XCTAssertTrue(signInButton.isEnabled, "Sign In button should be enabled when both fields are filled")
        signInButton.tap()

        // After a successful mock sign-in the home tab bar should appear.
        XCTAssertTrue(
            app.tabBars.element.waitForExistence(timeout: 5),
            "Home tab bar should appear after successful login"
        )
    }

    // MARK: - Disabled state

    /// Sign In button must be disabled when both fields are empty.
    func test_signInButton_disabledWhenFieldsEmpty() {
        let signInButton = app.buttons["signInButton"]
        XCTAssertTrue(signInButton.waitForExistence(timeout: 5))
        XCTAssertFalse(signInButton.isEnabled, "Sign In button must be disabled when both fields are empty")
    }

    /// Sign In button must remain disabled when only username is filled.
    func test_signInButton_disabledWithUsernameOnly() {
        let usernameField = app.textFields["usernameField"]
        XCTAssertTrue(usernameField.waitForExistence(timeout: 5))

        usernameField.tap()
        usernameField.typeText("user@example.com")

        let signInButton = app.buttons["signInButton"]
        XCTAssertFalse(signInButton.isEnabled, "Sign In button must be disabled when password is empty")
    }

    /// Sign In button must remain disabled when only password is filled.
    func test_signInButton_disabledWithPasswordOnly() {
        // Use the show-password toggle so we can interact with a plain TextField.
        let signInButton = app.buttons["signInButton"]
        XCTAssertTrue(signInButton.waitForExistence(timeout: 5))

        let passwordField = app.secureTextFields["passwordField"]
        XCTAssertTrue(passwordField.waitForExistence(timeout: 5))
        passwordField.tap()
        passwordField.typeText("Password1!")

        XCTAssertFalse(signInButton.isEnabled, "Sign In button must be disabled when username is empty")
    }

    // MARK: - Password visibility toggle

    /// Tapping the eye toggle should switch the password field to a plain TextField.
    func test_passwordVisibilityToggle_showsAndHidesPassword() {
        // The field starts as a SecureField.
        XCTAssertTrue(
            app.secureTextFields["passwordField"].waitForExistence(timeout: 5),
            "Password field should start as a secure text field"
        )

        // Tap the toggle button — query by accessibility identifier (stable, localisation-safe).
        let toggleButton = app.buttons["showPasswordButton"]
        XCTAssertTrue(toggleButton.waitForExistence(timeout: 5))
        toggleButton.tap()

        // After toggling it should be a plain TextField.
        XCTAssertTrue(
            app.textFields["passwordField"].waitForExistence(timeout: 3),
            "Password field should become a plain text field after tapping show"
        )

        // Tap again to hide — query by accessibility identifier.
        let hideButton = app.buttons["hidePasswordButton"]
        XCTAssertTrue(hideButton.waitForExistence(timeout: 5))
        hideButton.tap()

        XCTAssertTrue(
            app.secureTextFields["passwordField"].waitForExistence(timeout: 3),
            "Password field should revert to a secure text field after tapping hide"
        )
    }
}
