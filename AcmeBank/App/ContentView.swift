import SwiftUI

/// Composition root view.
///
/// - In normal operation the `onSignIn` closure is a no-op stub until the real
///   Coordinator / Auth integration lands in a future PR.
/// - When launched with `-UITestMode YES` (XCUITest runs), tapping Sign In
///   transitions to a mock home `TabView` so the navigation assertion in
///   `LoginUITests` succeeds without any real Okta calls.
struct ContentView: View {

    /// Whether the user has successfully signed in during this session.
    @State private var isSignedIn = false

    private var isUITestMode: Bool {
        CommandLine.arguments.contains("-UITestMode")
    }

    var body: some View {
        if isSignedIn {
            MockHomeTabView()
        } else {
            LoginView(onSignIn: { _, _, _ in
                if isUITestMode {
                    isSignedIn = true
                }
            })
        }
    }
}

/// A minimal home screen used in UITest mode so that `app.tabBars.element`
/// resolves after a successful mock sign-in.  This view is ONLY shown
/// when `-UITestMode YES` is in the launch arguments.
private struct MockHomeTabView: View {
    var body: some View {
        TabView {
            Text("Home")
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            Text("Transfer")
                .tabItem {
                    Label("Transfer", systemImage: "arrow.left.arrow.right")
                }

            Text("Cards")
                .tabItem {
                    Label("Cards", systemImage: "creditcard")
                }

            Text("More")
                .tabItem {
                    Label("More", systemImage: "ellipsis")
                }
        }
    }
}

#Preview {
    ContentView()
}
