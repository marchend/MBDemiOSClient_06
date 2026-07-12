import SwiftUI

/// Bootstrap placeholder view.
/// Future PRs replace this with the MVVM + Coordinator root (RootView / AppCoordinator).
struct ContentView: View {
    var body: some View {
        Text("AcmeBank")
            .font(.largeTitle)
            .fontWeight(.bold)
            .multilineTextAlignment(.center)
            .accessibilityLabel("AcmeBank")
    }
}

#Preview {
    ContentView()
}
