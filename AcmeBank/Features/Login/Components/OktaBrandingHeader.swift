import SwiftUI

/// Static decorative top strip shown on the login screen.
///
/// Left side: lock icon + `acmebank.okta.com` label.
/// Right side: Okta logo image.
/// All elements use `.secondary` colour — no red or accent colour.
struct OktaBrandingHeader: View {

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock")
                .imageScale(.small)
                .foregroundStyle(Color.secondary)

            Text("acmebank.okta.com")
                .font(.caption)
                .foregroundStyle(Color.secondary)

            Spacer()

            Image("okta_logo")
                .resizable()
                .scaledToFit()
                .frame(height: 18)
                .foregroundStyle(Color.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

#Preview {
    OktaBrandingHeader()
        .background(Color(uiColor: .systemBackground))
}
