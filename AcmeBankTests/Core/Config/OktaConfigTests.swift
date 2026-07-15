import XCTest
@testable import AcmeBank

/// Unit tests for `OktaConfig.load(from:)`.
///
/// All tests use the `load(from:)` overload that accepts a plain dictionary
/// so they exercise the logic without depending on `Bundle.main` state.
final class OktaConfigTests: XCTestCase {

    // MARK: - Helpers

    /// A dictionary with four fully-configured (non-placeholder) Okta values.
    private var configuredInfo: [String: Any] {
        [
            "OktaIssuer":      "https://dev-99999999.okta.com/oauth2/default",
            "OktaClientId":    "0oa1234567890abcdef1",
            "OktaRedirectUri": "com.acmebank.mobile:/callback",
            "OktaScopes":      "openid profile email offline_access",
        ]
    }

    // MARK: - Configured

    func test_load_allKeysPresent_returnsConfigured() {
        let result = OktaConfig.load(from: configuredInfo)

        guard case .configured(let issuer, let clientId, let redirectUri, let scopes) = result else {
            XCTFail("Expected .configured but got \(result)")
            return
        }

        XCTAssertEqual(issuer.absoluteString, "https://dev-99999999.okta.com/oauth2/default")
        XCTAssertEqual(clientId, "0oa1234567890abcdef1")
        XCTAssertEqual(redirectUri.absoluteString, "com.acmebank.mobile:/callback")
        XCTAssertEqual(scopes, "openid profile email offline_access")
    }

    // MARK: - Placeholder sentinels

    func test_load_issuerIsPlaceholder_returnsNotConfigured() {
        var info = configuredInfo
        info["OktaIssuer"] = "PLACEHOLDER_OKTA_ISSUER"

        let result = OktaConfig.load(from: info)

        guard case .notConfigured(let reason) = result else {
            XCTFail("Expected .notConfigured but got \(result)")
            return
        }
        XCTAssertTrue(
            reason.contains("OktaIssuer"),
            "Reason should name the sentinel key; got: \(reason)"
        )
    }

    func test_load_clientIdIsPlaceholder_returnsNotConfigured() {
        var info = configuredInfo
        info["OktaClientId"] = "PLACEHOLDER_OKTA_CLIENT_ID"

        let result = OktaConfig.load(from: info)

        guard case .notConfigured(let reason) = result else {
            XCTFail("Expected .notConfigured but got \(result)")
            return
        }
        XCTAssertTrue(
            reason.contains("OktaClientId"),
            "Reason should name the sentinel key; got: \(reason)"
        )
    }

    func test_load_redirectUriIsPlaceholder_returnsNotConfigured() {
        var info = configuredInfo
        info["OktaRedirectUri"] = "PLACEHOLDER_OKTA_REDIRECT_URI"

        let result = OktaConfig.load(from: info)

        guard case .notConfigured(let reason) = result else {
            XCTFail("Expected .notConfigured but got \(result)")
            return
        }
        XCTAssertTrue(
            reason.contains("OktaRedirectUri"),
            "Reason should name the sentinel key; got: \(reason)"
        )
    }

    func test_load_scopesIsPlaceholder_returnsNotConfigured() {
        var info = configuredInfo
        info["OktaScopes"] = "PLACEHOLDER_OKTA_SCOPES"

        let result = OktaConfig.load(from: info)

        guard case .notConfigured(let reason) = result else {
            XCTFail("Expected .notConfigured but got \(result)")
            return
        }
        XCTAssertTrue(
            reason.contains("OktaScopes"),
            "Reason should name the sentinel key; got: \(reason)"
        )
    }

    /// Iterates each of the four keys and confirms that a placeholder in
    /// any single key surfaces `.notConfigured`.
    func test_load_anyKeyIsPlaceholder_returnsNotConfigured() {
        let keysAndSentinels: [(String, String)] = [
            ("OktaIssuer",      "PLACEHOLDER_OKTA_ISSUER"),
            ("OktaClientId",    "PLACEHOLDER_OKTA_CLIENT_ID"),
            ("OktaRedirectUri", "PLACEHOLDER_OKTA_REDIRECT_URI"),
            ("OktaScopes",      "PLACEHOLDER_OKTA_SCOPES"),
        ]

        for (key, sentinel) in keysAndSentinels {
            var info = configuredInfo
            info[key] = sentinel

            let result = OktaConfig.load(from: info)

            if case .configured = result {
                XCTFail("Expected .notConfigured when \(key)=\(sentinel) but got .configured")
            }
        }
    }

    // MARK: - Missing keys

    func test_load_missingIssuer_returnsNotConfigured() {
        var info = configuredInfo
        info.removeValue(forKey: "OktaIssuer")

        let result = OktaConfig.load(from: info)

        guard case .notConfigured(let reason) = result else {
            XCTFail("Expected .notConfigured but got \(result)")
            return
        }
        XCTAssertTrue(
            reason.contains("OktaIssuer"),
            "Reason should name the missing key; got: \(reason)"
        )
    }

    func test_load_allKeysMissing_returnsNotConfigured() {
        let result = OktaConfig.load(from: [:])

        if case .configured = result {
            XCTFail("Expected .notConfigured for empty dictionary but got .configured")
        }
    }

    // MARK: - Reason string

    func test_load_notConfigured_reasonContainsKeyName() {
        // Use a placeholder for OktaClientId; reason must name the key.
        var info = configuredInfo
        info["OktaClientId"] = "PLACEHOLDER_OKTA_CLIENT_ID"

        guard case .notConfigured(let reason) = OktaConfig.load(from: info) else {
            XCTFail("Expected .notConfigured")
            return
        }
        XCTAssertTrue(
            reason.contains("OktaClientId"),
            "Reason must name the problematic key. Got: \(reason)"
        )
    }
}
