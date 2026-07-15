# MBDemiOSClient_06

## Getting Started

After cloning, run the one-time setup script to install XcodeGen and generate
the Xcode project:

```bash
./setup.sh
```

---

## Okta Local Setup

The app reads its Okta tenant configuration from the built `Info.plist` at
runtime.  A Xcode Run Script build phase (`Scripts/inject_okta_config.sh`)
writes the values from four environment variables into the built plist
during every build.  **No credential is committed to the repository** — the
source `Info.plist` always contains `PLACEHOLDER_OKTA_*` sentinels; the
real values live only in your build environment.

If the env vars are absent the build still succeeds; `OktaConfig.load()`
returns `.notConfigured(reason:)` and the login screen surfaces the reason
via an inline error banner instead of crashing.

### Environment variables

| Variable | Example value |
|---|---|
| `OKTA_ISSUER` | `https://dev-12345678.okta.com/oauth2/default` |
| `OKTA_CLIENT_ID` | `0oa1abc2defGHIJKL3n4` |
| `OKTA_REDIRECT_URI` | `com.acmebank.mobile:/callback` |
| `OKTA_SCOPES` | `openid profile email offline_access` |

### 3 ways to supply the variables

#### 1. `launchctl setenv` — for GUI-launched Xcode

Xcode launched from the Dock or Spotlight does **not** inherit your shell
environment. Set the vars system-wide so Xcode's build phases can see them:

```bash
launchctl setenv OKTA_ISSUER      "https://dev-12345678.okta.com/oauth2/default"
launchctl setenv OKTA_CLIENT_ID   "0oa1abc2defGHIJKL3n4"
launchctl setenv OKTA_REDIRECT_URI "com.acmebank.mobile:/callback"
launchctl setenv OKTA_SCOPES      "openid profile email offline_access"
```

You must restart Xcode after running `launchctl setenv`. The vars persist
until your next logout / reboot.

#### 2. `export` in `~/.zshrc` + `xed .` — for shell-launched Xcode

Add `export` lines to your shell profile so Xcode inherits them when
launched from a shell session:

```bash
# ~/.zshrc
export OKTA_ISSUER="https://dev-12345678.okta.com/oauth2/default"
export OKTA_CLIENT_ID="0oa1abc2defGHIJKL3n4"
export OKTA_REDIRECT_URI="com.acmebank.mobile:/callback"
export OKTA_SCOPES="openid profile email offline_access"
```

Then open Xcode from the same shell session:

```bash
source ~/.zshrc
xed .
```

> **Why `xed .` and not double-clicking?** Xcode build phases run in a
> subshell that inherits the environment of the process that launched
> Xcode.  A GUI-launched Xcode inherits `launchd`'s environment (hence
> the `launchctl` option above), while a shell-launched Xcode inherits
> your terminal's exports.  If you double-click the `.xcodeproj`, your
> shell exports are invisible to the build.

#### 3. CI / GitHub Actions secrets

Set repository or organisation secrets named `OKTA_ISSUER`,
`OKTA_CLIENT_ID`, `OKTA_REDIRECT_URI`, and `OKTA_SCOPES`, then expose
them as environment variables in your workflow step:

```yaml
- name: Build & Test
  env:
    OKTA_ISSUER:       ${{ secrets.OKTA_ISSUER }}
    OKTA_CLIENT_ID:    ${{ secrets.OKTA_CLIENT_ID }}
    OKTA_REDIRECT_URI: ${{ secrets.OKTA_REDIRECT_URI }}
    OKTA_SCOPES:       ${{ secrets.OKTA_SCOPES }}
  run: |
    xcodebuild test \
      -scheme AcmeBank \
      -destination 'platform=iOS Simulator,name=iPhone 16'
```

When the secrets are absent (e.g. on a fork's PR build), the app still
compiles and the unit tests run — only the end-to-end Okta flow is
skipped via `XCTSkipIf`.

---

## Project structure

```
AcmeBank/
├── App/                        # @main entry point + ContentView
├── Core/
│   └── Config/
│       └── OktaConfig.swift    # Runtime placeholder-detection enum
├── Features/
│   └── Login/                  # LoginView + LoginViewModel
├── Resources/
│   └── Info.plist              # Source plist (PLACEHOLDER_OKTA_* sentinels)
└── DesignSystem/               # Colors + Typography

AcmeBankTests/
└── Core/
    └── Config/
        └── OktaConfigTests.swift

Scripts/
└── inject_okta_config.sh       # Run Script: reads OKTA_* env → plutil → built plist
```
