#!/usr/bin/env bash
# One-time setup: stores notarisation credentials in your login Keychain under
# the profile name release.sh uses. Nothing is written to the repo.
#
# Needs an app-specific password from https://account.apple.com
# (Sign-In and Security → App-Specific Passwords). notarytool prompts for it.
set -euo pipefail

PROFILE="${NOTARY_PROFILE:-LANscape-notary}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEAM_ID="$(awk -F= '/^[[:space:]]*DEVELOPMENT_TEAM[[:space:]]*=/ { gsub(/[[:space:];]/, "", $2); print $2 }' "$ROOT/Config/Local.xcconfig" 2>/dev/null || true)"
[[ "$TEAM_ID" =~ ^[A-Z0-9]{10}$ ]] || { echo "Set DEVELOPMENT_TEAM in Config/Local.xcconfig (copy Config/Local.xcconfig.example)." >&2; exit 1; }

read -r -p "Apple ID email: " APPLE_ID
xcrun notarytool store-credentials "$PROFILE" --apple-id "$APPLE_ID" --team-id "$TEAM_ID"
echo "Saved notary profile '$PROFILE'."
