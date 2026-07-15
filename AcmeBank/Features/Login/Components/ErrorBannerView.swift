import SwiftUI

/// Reusable inline error banner.
///
/// Renders nothing (zero height) when `message` is `nil`.
/// Uses monochrome system colours — no red or accent colour.
struct ErrorBannerView: View {

    let message: String?

    var body: some View {
        if let message {
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.primary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color(uiColor: .secondarySystemBackground))
                )
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        ErrorBannerView(message: "Invalid username or password.")
        ErrorBannerView(message: nil)   // should render nothing
    }
    .padding()
}
