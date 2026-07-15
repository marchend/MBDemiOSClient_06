import Foundation

/// The runtime Okta configuration state derived from the built Info.plist.
///
/// Build-time injection: the Xcode Run Script phase (`Scripts/inject_okta_config.sh`)
/// reads the `OKTA_*` environment variables and writes real values — or
/// `PLACEHOLDER_OKTA_*` sentinels when the vars are absent — into the built
/// Info.plist.  `OktaConfig.load()` reads those keys at runtime and returns
/// either `.configured` (all keys are real) or `.notConfigured(reason:)`
/// (any key is a sentinel or missing).
///
/// Never `fatalError` on a missing/placeholder key — the app must launch
/// cleanly and surface the reason via an inline error banner instead.
enum OktaConfig {

    /// All four Okta keys are present and non-placeholder: the SDK can be initialised.
    case configured(
        issuer: URL,
        clientId: String,
        redirectUri: URL,
        scopes: String
    )

    /// At least one key is absent or still set to a `PLACEHOLDER_OKTA_*` sentinel.
    case notConfigured(reason: String)

    // MARK: - Sentinel detection

    /// Substrings that identify a placeholder/unconfigured value.
    /// Must match the sentinel strings written by `inject_okta_config.sh`
    /// and committed in `AcmeBank/Resources/Info.plist`.
    private static let placeholderMarkers: [String] = [
        "PLACEHOLDER_OKTA_",
    ]

    // MARK: - Factory

    /// Reads the four Okta keys from `Bundle.main.infoDictionary` and
    /// returns the appropriate configuration state.
    ///
    /// - Returns: `.configured` when all keys contain real, non-placeholder
    ///   values; `.notConfigured(reason:)` otherwise.
    static func load() -> OktaConfig {
        load(from: Bundle.main.infoDictionary ?? [:])
    }

    /// Internal overload that accepts an arbitrary dictionary, enabling
    /// unit tests to exercise the logic without touching `Bundle.main`.
    static func load(from info: [String: Any]) -> OktaConfig {
        let issuerString    = info["OktaIssuer"]      as? String ?? ""
        let clientId        = info["OktaClientId"]    as? String ?? ""
        let redirectString  = info["OktaRedirectUri"] as? String ?? ""
        let scopes          = info["OktaScopes"]      as? String ?? ""

        // Check for empty values (key absent or empty string).
        let namedValues: [(name: String, value: String)] = [
            ("OktaIssuer",      issuerString),
            ("OktaClientId",    clientId),
            ("OktaRedirectUri", redirectString),
            ("OktaScopes",      scopes),
        ]

        for (name, value) in namedValues where value.isEmpty {
            return .notConfigured(
                reason: "\(name) is missing from Info.plist. "
                    + "Set the OKTA_* environment variables and rebuild "
                    + "(see README \u{2192} Okta Local Setup)."
            )
        }

        // Check for placeholder sentinels.
        for (name, value) in namedValues {
            for marker in placeholderMarkers where value.hasPrefix(marker) || value.contains(marker) {
                return .notConfigured(
                    reason: "\(name) is still set to a placeholder value (\(value)). "
                        + "Set the OKTA_* environment variables and rebuild "
                        + "(see README \u{2192} Okta Local Setup)."
                )
            }
        }

        // Validate URLs.
        guard let issuerURL = URL(string: issuerString) else {
            return .notConfigured(
                reason: "OktaIssuer (\(issuerString)) is not a valid URL. "
                    + "Check OKTA_ISSUER and rebuild."
            )
        }

        guard let redirectURL = URL(string: redirectString) else {
            return .notConfigured(
                reason: "OktaRedirectUri (\(redirectString)) is not a valid URL. "
                    + "Check OKTA_REDIRECT_URI and rebuild."
            )
        }

        return .configured(
            issuer: issuerURL,
            clientId: clientId,
            redirectUri: redirectURL,
            scopes: scopes
        )
    }
}
