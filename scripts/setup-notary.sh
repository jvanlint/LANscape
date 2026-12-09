#!/usr/bin/env bash
# One-time setup: stores notarisation credentials in your login Keychain under
# the profile name release.sh uses. Nothing is written to the repo.
#
# Needs an app-specific password from https://account.apple.com
# (Sign-In and Security → App-Specific Passwords). notarytool prompts for it.
set -euo pipefail

PROFILE="${NOTARY_PROFILE:-LANscape-notary}"
TEAM_ID="952LYY5FW2"

read -r -p "Apple ID email: " APPLE_ID
xcrun notarytool store-credentials "$PROFILE" --apple-id "$APPLE_ID" --team-id "$TEAM_ID"
echo "Saved notary profile '$PROFILE'."
