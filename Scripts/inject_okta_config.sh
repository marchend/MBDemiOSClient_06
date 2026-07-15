#!/usr/bin/env bash
# inject_okta_config.sh — Xcode Run Script build phase
#
# Reads Okta configuration from environment variables and writes the values
# into the built Info.plist using `plutil -replace`.  When a variable is
# unset or empty, a PLACEHOLDER_OKTA_* sentinel is written instead so that
# the app can detect the unconfigured state at runtime without crashing.
#
# Environment variables (set via `launchctl setenv` for GUI Xcode, or
# `export` in ~/.zshrc when launching Xcode from a shell with `xed .`):
#   OKTA_ISSUER       — e.g. https://dev-12345678.okta.com/oauth2/default
#   OKTA_CLIENT_ID    — the Okta app client ID
#   OKTA_REDIRECT_URI — e.g. com.acmebank.mobile:/callback
#   OKTA_SCOPES       — e.g. openid profile email offline_access
#
# No credential ever reaches a committed source file via this script.
# The built Info.plist is written into ${TARGET_BUILD_DIR}/${INFOPLIST_PATH}
# which lives in DerivedData — not in the source tree.

set -euo pipefail

BUILT_PLIST="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"

if [ ! -f "${BUILT_PLIST}" ]; then
  echo "warning: inject_okta_config.sh — built Info.plist not found at ${BUILT_PLIST}; skipping injection."
  exit 0
fi

# Helper: write a string value into the plist at the given key.
inject_key() {
  local key="$1"
  local value="$2"
  /usr/bin/plutil -replace "${key}" -string "${value}" "${BUILT_PLIST}"
}

# OKTA_ISSUER
if [ -n "${OKTA_ISSUER:-}" ]; then
  inject_key "OktaIssuer" "${OKTA_ISSUER}"
else
  inject_key "OktaIssuer" "PLACEHOLDER_OKTA_ISSUER"
fi

# OKTA_CLIENT_ID
if [ -n "${OKTA_CLIENT_ID:-}" ]; then
  inject_key "OktaClientId" "${OKTA_CLIENT_ID}"
else
  inject_key "OktaClientId" "PLACEHOLDER_OKTA_CLIENT_ID"
fi

# OKTA_REDIRECT_URI
if [ -n "${OKTA_REDIRECT_URI:-}" ]; then
  inject_key "OktaRedirectUri" "${OKTA_REDIRECT_URI}"
else
  inject_key "OktaRedirectUri" "PLACEHOLDER_OKTA_REDIRECT_URI"
fi

# OKTA_SCOPES
if [ -n "${OKTA_SCOPES:-}" ]; then
  inject_key "OktaScopes" "${OKTA_SCOPES}"
else
  inject_key "OktaScopes" "PLACEHOLDER_OKTA_SCOPES"
fi

echo "inject_okta_config.sh — Okta keys written to ${BUILT_PLIST}"
