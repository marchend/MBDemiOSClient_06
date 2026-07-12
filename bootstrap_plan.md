# Bootstrap Plan — AcmeBank iOS

## In scope (this PR)

### Project name + tech stack decisions
- **App name:** AcmeBank
- **Platform:** iOS 17+, Swift 5.10
- **UI Framework:** SwiftUI (spec-mandated)
- **Architecture:** MVVM + Coordinator (deferred beyond skeleton entry point)
- **Project file:** XcodeGen `project.yml` (never hand-crafted .pbxproj)
- **Test framework:** XCTest (unit) — one trivial smoke test
- **Minimum Xcode:** 16.0
- **Bundle ID:** `com.acmebank.mobile`

### Directory structure (Hello World only)
```
.
├── project.yml                   # XcodeGen spec
├── setup.sh                      # one-shot materialisation script
├── .gitignore                    # iOS / XcodeGen / macOS ignores
├── bootstrap_plan.md
├── bootstrap.md
├── CLAUDE.md
├── AGENT.md
├── AcmeBank/
│   ├── App/
│   │   └── AcmeBankApp.swift     # @main SwiftUI entry point
│   ├── ContentView.swift         # Hello World placeholder view
│   ├── AcmeBank.entitlements     # Keychain access group stub
│   ├── PrivacyInfo.xcprivacy     # Privacy manifest stub
│   └── Resources/
│       └── Assets.xcassets/
│           ├── Contents.json
│           └── AppIcon.appiconset/
│               └── Contents.json
└── AcmeBankTests/
    └── AcmeBankTests.swift       # one trivial smoke test
```

### Files this PR creates
| File | Purpose |
|---|---|
| `project.yml` | XcodeGen project spec — sources globs, targets, scheme |
| `setup.sh` | Installs XcodeGen if missing, runs `xcodegen generate`, opens Xcode |
| `.gitignore` | Prevents committing generated `.xcodeproj`, DerivedData, etc. |
| `AcmeBank/App/AcmeBankApp.swift` | SwiftUI `@main` App entry point |
| `AcmeBank/ContentView.swift` | Hello World placeholder `Text("AcmeBank")` view |
| `AcmeBank/AcmeBank.entitlements` | Keychain access group stub |
| `AcmeBank/PrivacyInfo.xcprivacy` | Privacy manifest (UserDefaults reason CA92.1) |
| `AcmeBank/Resources/Assets.xcassets/Contents.json` | Asset catalog metadata |
| `AcmeBank/Resources/Assets.xcassets/AppIcon.appiconset/Contents.json` | AppIcon stub (avoids actool error) |
| `AcmeBankTests/AcmeBankTests.swift` | Single XCTest smoke test — proves test runner works |
| `CLAUDE.md` / `AGENT.md` | Project docs for human and AI agents |

### How to run locally
```bash
./setup.sh
# or manually:
brew install xcodegen
xcodegen generate
open AcmeBank.xcodeproj
```
Then build with ⌘B and run on an iOS 17 simulator with ⌘R.

### How to run tests
```bash
xcodebuild test \
  -scheme AcmeBank \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO
```

### Definition of Hello World
The app launches on an iOS 17+ simulator and displays a single centred screen with the text **"AcmeBank"** on a system-background colour. One XCTest passes, proving the test runner can compile and link against the app module.

---

## Out of scope — deferred to future work

- **Okta OIDC authentication** (`AuthService`, `KeychainStore`, `UserSession`, `Okta.plist`) — future PR
- **MVVM + Coordinator pattern** (`AppCoordinator`, `LoginCoordinator`, `TabBarCoordinator`, `HomeCoordinator`, etc.) — future PR
- **Networking layer** (`APIClient`, `APIRouter`, `APIError`, `RequestInterceptor`) — future PR
- **Domain models** (`Account`, `Transaction`, `Customer`, `TransferRequest`) — future PR
- **Repository protocols** (`AccountRepositoryProtocol`, `TransactionRepositoryProtocol`, etc.) — future PR
- **Mock data layer** (`MockAccountRepository`, `MockTransactionRepository`, `MockCustomerRepository`) — future PR
- **Remote data layer** (`AccountAPIRepository`, `TransactionAPIRepository`, `CustomerAPIRepository`) — future PR
- **Feature screens** — Login, Home Dashboard, Accounts, Transfer, Cards, More — future PRs
- **Design system** (`Colors.swift`, `Typography.swift`, full `Assets.xcassets`) — future PR
- **Internal notifications** (`AppNotification`, `NotificationPublisher`, `NotificationKey`) — future PR
- **SwiftLint** (`.swiftlint.yml` config) — future PR
- **CI GitHub Actions workflow** (`ios-build.yml`) — future PR
- **XCUITest target** (`AcmeBankUITests`) — deferred; requires real screen flows to test
- **`RootView.swift`** (login/session routing) — future PR
- **Extensions** (`Decimal+Currency`, `Date+Greeting`, `String+Initials`) — future PR
- **xcconfig-based build config** (`API_BASE_URL` injection) — future PR
- **Home Dashboard BFF** (`GET /v1/home`, `HomeRepository`, `HomeDashboard` model) — future PR
