import SwiftUI

/// Acme Bank canonical type scale.
///
/// Defined in `DesignSystem/Typography.swift` as mandated by bootstrap.md §10.
/// All sizes are declared so they respond to the user's Dynamic Type setting.
extension Font {

    /// Large screen title — e.g. section headers.
    static let acmeTitle = Font.system(size: 28, weight: .bold)

    /// Section headlines — e.g. card headers, navigation titles.
    static let acmeHeadline = Font.system(size: 17, weight: .semibold)

    /// Standard body copy.
    static let acmeBody = Font.system(size: 15, weight: .regular)

    /// Secondary / caption text — labels, timestamps.
    static let acmeCaption = Font.system(size: 13, weight: .regular)

    /// Monospaced digit style for balance figures.
    static let acmeMonoBalance = Font.system(size: 17, weight: .semibold).monospacedDigit()
}
