import XCTest
@testable import AcmeBank

final class LoginViewModelTests: XCTestCase {

    // MARK: - canSignIn

    func testCanSignIn_falseWhenBothEmpty() {
        let sut = LoginViewModel()
        // Both fields start empty by default.
        XCTAssertFalse(sut.canSignIn)
    }

    func testCanSignIn_falseWhenUsernameOnly() {
        let sut = LoginViewModel()
        sut.username = "user@example.com"
        // password is still empty.
        XCTAssertFalse(sut.canSignIn)
    }

    func testCanSignIn_falseWhenPasswordOnly() {
        let sut = LoginViewModel()
        sut.password = "s3cr3t"
        // username is still empty.
        XCTAssertFalse(sut.canSignIn)
    }

    func testCanSignIn_trueWhenBothFilled() {
        let sut = LoginViewModel()
        sut.username = "user@example.com"
        sut.password = "s3cr3t"
        XCTAssertTrue(sut.canSignIn)
    }

    // MARK: - signIn()

    func testSignIn_invokesClosureWithCorrectArgs() {
        let sut = LoginViewModel()
        sut.username = "user@example.com"
        sut.password = "s3cr3t"
        sut.keepSignedIn = true

        var capturedUsername: String?
        var capturedPassword: String?
        var capturedKeepSignedIn: Bool?

        sut.onSignIn = { username, password, keepSignedIn in
            capturedUsername = username
            capturedPassword = password
            capturedKeepSignedIn = keepSignedIn
        }

        sut.signIn()

        XCTAssertEqual(capturedUsername, "user@example.com")
        XCTAssertEqual(capturedPassword, "s3cr3t")
        XCTAssertEqual(capturedKeepSignedIn, true)
    }

    func testSignIn_doesNotInvokeClosureWhenDisabled() {
        let sut = LoginViewModel()
        // username is empty so canSignIn is false.
        sut.password = "s3cr3t"

        var closureCalled = false
        sut.onSignIn = { _, _, _ in closureCalled = true }

        sut.signIn()

        XCTAssertFalse(closureCalled, "signIn() must not invoke closure when canSignIn is false")
    }

    // MARK: - Default state

    func testErrorMessage_defaultsToNil() {
        let sut = LoginViewModel()
        XCTAssertNil(sut.errorMessage)
    }

    func testIsPasswordVisible_defaultsFalse() {
        let sut = LoginViewModel()
        XCTAssertFalse(sut.isPasswordVisible)
    }
}
