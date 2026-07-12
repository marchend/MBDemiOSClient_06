import XCTest
@testable import AcmeBank

/// Bootstrap proof-of-life: verifies the test target compiles and links
/// against the app module. Real behaviour tests belong in feature stories.
final class AcmeBankTests: XCTestCase {

    func test_contentView_initializes() {
        // Instantiating ContentView proves the test target links correctly
        // against the AcmeBank module. No UI rendering assertions — those
        // belong in feature-level XCUITest stories.
        _ = ContentView()
    }
}
