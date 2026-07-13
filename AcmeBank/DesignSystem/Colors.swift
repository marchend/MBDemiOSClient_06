import SwiftUI

/// Acme Bank canonical colour palette.
///
/// **The app is STRICTLY MONOCHROME — navy + white + greys ONLY.**
/// There are NO semantic colours: amounts, badges, status icons, and
/// account-type tiles are NEVER red or green.  This palette is the
/// COMPLETE set — do not add accent colours.
///
/// Defined in `DesignSystem/Colors.swift` as mandated by bootstrap.md §10.
extension Color {

    /// Primary navy — logo, SIGNED-IN card, account-type tiles, avatars, primary button.
    static let acmeNavy = Color(hex: "#1B2A4A")

    /// Screen background.
    static let acmeBackground = Color(hex: "#F2F3F5")

    /// Cards and input fields.
    static let acmeSurface = Color.white

    /// ALL amounts + primary text (positive AND negative).
    static let acmeText = Color(hex: "#1A1A1A")

    /// Secondary / caption text.
    static let acmeSubtext = Color(hex: "#6B7280")

    // NO acmeGreen / acmeBadgeRed — semantic colour is deliberately absent.
}

// MARK: - Hex initialiser

private extension Color {
    /// Creates a `Color` from a CSS-style hex string, e.g. `"#1B2A4A"` or `"1B2A4A"`.
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let red, green, blue: Double
        switch hex.count {
        case 6:
            red   = Double((int >> 16) & 0xFF) / 255.0
            green = Double((int >>  8) & 0xFF) / 255.0
            blue  = Double( int        & 0xFF) / 255.0
        default:
            red = 1; green = 1; blue = 1
        }

        self.init(red: red, green: green, blue: blue)
    }
}
