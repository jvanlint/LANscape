#!/usr/bin/env bash
# One-time setup: creates LANscape's Sparkle EdDSA signing key in your login
# Keychain (or reuses it if it exists) and writes the public half into
# Config/Info.plist. The private key never leaves the Keychain.
#
# Back it up afterwards: if it's lost, installed copies can't accept updates.
#   build/DerivedData/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys --account LANscape -x <file>
set -euo pipefail

ACCOUNT="LANscape"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

DD="$ROOT/build/DerivedData"
xcodebuild -resolvePackageDependencies -project LANscape.xcodeproj -scheme LANscape -derivedDataPath "$DD" -quiet
BIN="$DD/SourcePackages/artifacts/sparkle/Sparkle/bin"

echo "Creating or finding the Sparkle key (allow Keychain access if asked)…"
"$BIN/generate_keys" --account "$ACCOUNT" >/dev/null
PUBLIC_KEY="$("$BIN/generate_keys" --account "$ACCOUNT" -p)"
/usr/libexec/PlistBuddy -c "Set :SUPublicEDKey $PUBLIC_KEY" Config/Info.plist

echo
echo "Public key: $PUBLIC_KEY"
echo "Saved to Config/Info.plist (SUPublicEDKey). Commit that change."
echo "Back up the private key with:"
echo "  \"$BIN/generate_keys\" --account $ACCOUNT -x ~/Desktop/lanscape-sparkle-key.txt"
echo "then store it in a password manager and delete the file."
