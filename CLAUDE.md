# AcmeBank iOS — Project Guide

## Overview
AcmeBank is an iOS 17+ banking app built with SwiftUI, following MVVM + Coordinator
architecture. It provides account management, transaction history, fund transfers,
bill payments, and Okta OIDC authentication. This repo currently contains the
Hello-World bootstrap scaffold; all features are implemented in follow-up PRs.

## Tech Stack
| Item | Value |
|---|---|
| Platform | iOS 17+, Swift 5.10, Xcode 16+ |
| UI Framework | SwiftUI |
| Architecture | MVVM + Coordinator (`NavigationStack`) |
| Auth | Okta OIDC (`okta-mobile-swift` 2.x) |
| Networking | `URLSession` + async/await |
| DI | Constructor injection (no service locator) |
| Notifications | `NotificationCenter` with typed `AppNotification` wrappers |
| Project file | XcodeGen (`project.yml`) — never hand-edit `.pbxproj` |
| Test runner | XCTest (unit) + XCUITest (UI, critical flows only) |
| Bundle ID | `com.acmebank.mobile` |

## Running Locally
```bash
./setup.sh          # installs XcodeGen if needed, generates .xcodeproj, opens Xcode
```
Manual fallback (locked-down machines):
```bash
brew install xcodegen
xcodegen generate
open AcmeBank.xcodeproj
```
Build: ⌘B · Run on iOS 17 Simulator: ⌘R

## Running Tests
```bash
xcodebuild test \
  -scheme AcmeBank \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO
```

## Key Directory Structure
```
AcmeBank/
├── App/            # @main entry point, AppCoordinator, RootView (deferred)
├── Core/           # Auth, Networking, Notifications, Extensions (deferred)
├── Domain/         # Models + Repository protocols (deferred)
├── Data/           # Remote + Mock repository implementations (deferred)
├── Features/       # Login, Home, Accounts, Transfer, Cards, More (deferred)
├── DesignSystem/   # Colors, Typography (deferred)
└── Resources/      # Assets.xcassets, PrivacyInfo.xcprivacy
AcmeBankTests/      # XCTest unit tests (one smoke test shipped)
project.yml         # XcodeGen spec — source of truth for .xcodeproj
setup.sh            # One-shot project materialisation script
```

## Planned Architecture (from spec)
- `AppCoordinator` (root `ObservableObject`) → `LoginCoordinator` / `TabBarCoordinator` **(deferred — future PR)**
- `AuthService` — Okta OIDC sign-in/out, token refresh **(deferred — future PR)**
- `KeychainStore` — token persistence; use `kSecUseDataProtectionKeychain: true` for CI **(deferred — future PR)**
- `UserSession` — value type passed through coordinators, never stored in UserDefaults **(deferred — future PR)**
- `APIClient` — `URLSession` + async/await, `JSONDecoder` snake_case + ISO-8601 **(deferred — future PR)**
- `APIRouter` — typed endpoint enum **(deferred — future PR)**
- `RequestInterceptor` — injects Bearer token, calls `refreshTokenIfNeeded()` **(deferred — future PR)**
- Domain models: `Account`, `Transaction`, `Customer`, `TransferRequest` **(deferred — future PR)**
- Repository protocols in `Domain/`; concrete implementations in `Data/Remote/` and `Data/Mock/` **(deferred — future PR)**
- Feature screens: Login, Home Dashboard (BFF-driven `GET /v1/home`), Accounts, Transfer, Cards, More **(deferred — future PRs)**
- Design system: `Color` + `Font` extensions (monochrome navy/white/grey palette) **(deferred — future PR)**
- `AppNotification` typed wrappers + `NotificationPublisher` **(deferred — future PR)**
- SwiftLint (`.swiftlint.yml`, `-warnings-as-errors` in debug xcconfig) **(deferred — future PR)**
- CI GitHub Actions (`ios-build.yml`) **(deferred — future PR)**
- XCUITest target for Login / Transfer / Sign-out flows **(deferred — future PR)**
- `ContentView.swift` **(implemented in this PR — Hello World placeholder)**
- `AcmeBankApp.swift` **(implemented in this PR — @main entry)**
- `AcmeBankTests/AcmeBankTests.swift` **(implemented in this PR — smoke test)**

## Keychain Note for Feature Agents
When adding Keychain code, ALWAYS include `kSecUseDataProtectionKeychain: true` in
every query dictionary. This is required for CI (`CODE_SIGNING_ALLOWED=NO`) simulator
runs — the data-protection keychain bypasses access-group validation that fails without
a provisioning profile. The `AcmeBank.entitlements` file covers the signed-device path;
the flag covers the simulator path. Both are needed.

## Deferred Work
- Okta OIDC authentication (AuthService, KeychainStore, UserSession, Okta.plist)
- MVVM + Coordinator pattern (AppCoordinator, LoginCoordinator, TabBarCoordinator, HomeCoordinator)
- Networking layer (APIClient, APIRouter, APIError, RequestInterceptor)
- Domain models (Account, Transaction, Customer, TransferRequest)
- Repository protocols + Mock/Remote implementations
- Feature screens (Login, Home Dashboard, Accounts, Transfer, Cards, More)
- Design system (Colors.swift, Typography.swift, full asset catalog)
- Internal notifications (AppNotification, NotificationPublisher, NotificationKey)
- Extensions (Decimal+Currency, Date+Greeting, String+Initials)
- SwiftLint config (.swiftlint.yml)
- CI GitHub Actions workflow (ios-build.yml)
- XCUITest target (AcmeBankUITests) with Login / Transfer / Sign-out tests
- xcconfig-based build config (API_BASE_URL injection)
- Home Dashboard BFF (GET /v1/home, HomeRepository, HomeDashboard model)

## Git Workflow

> **Default PR target branch: `develop`.** Every feature/refactor/docs PR
> opens against `develop`. PRs are only opened against `qa`, `uat`, or
> `main` for explicit promotion PRs.

**Branch model (`develop` → `qa` → `uat` → `main`):**

| Branch  | Role                                 | Receives PRs from              | Promotes to |
|---------|--------------------------------------|--------------------------------|-------------|
| develop | Default integration branch           | feature branches               | qa          |
| qa      | First quality gate                   | develop (promotion PR)         | uat         |
| uat     | Pre-prod acceptance                  | qa (promotion PR)              | main        |
| main    | Production / release tags            | uat (promotion PR)             | tagged only |

All feature PRs MUST target `develop`. Never open a feature PR against
`qa`, `uat`, or `main`. Promotions happen via dedicated promotion PRs.
