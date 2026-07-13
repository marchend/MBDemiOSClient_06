import SwiftUI

/// Static decorative footer shown at the bottom of the login screen.
///
/// Centred "Secured by" caption followed by the small Okta logo.
/// No red or accent colour.
struct OktaBrandingFooter: View {

    var body: some View {
        HStack(spacing: 6) {
            Text("Secured by")
                .font(.caption)
                .foregroundStyle(Color.secondary)

            Image("okta_logo")
                .resizable()
                .scaledToFit()
                .frame(height: 14)
                .foregroundStyle(Color.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 8)
    }
}

#Preview {
    OktaBrandingFooter()
        .background(Color(uiColor: .systemBackground))
}
