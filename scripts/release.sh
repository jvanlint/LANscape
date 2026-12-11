#!/usr/bin/env bash
# Builds, signs (Developer ID), notarises and publishes LANscape as a GitHub Release,
# then adds it to the Sparkle appcast on GitHub Pages so installed copies update.
#
#   scripts/release.sh 1.1.0             # full release + appcast
#   scripts/release.sh 1.1.0 --draft     # draft GitHub release; appcast NOT updated
#   scripts/release.sh 1.1.0 --dry-run   # build, sign, notarise, generate appcast locally only
#   scripts/release.sh 1.1.0 --skip-tests
#
# One-time setup: scripts/setup-notary.sh and scripts/setup-sparkle-keys.sh
set -euo pipefail

APP="LANscape"
SCHEME="LANscape"
NOTARY_PROFILE="${NOTARY_PROFILE:-LANscape-notary}"
SPARKLE_ACCOUNT="LANscape"          # Keychain account holding the EdDSA private key
REPO="jvanlint/LANscape"
APPCAST="docs/appcast.xml"          # served at https://jvanlint.github.io/LANscape/appcast.xml
SITE="docs/index.html"              # served at https://jvanlint.github.io/LANscape/

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/build"
cd "$ROOT"
TEAM_ID="$(awk -F= '/^[[:space:]]*DEVELOPMENT_TEAM[[:space:]]*=/ { gsub(/[[:space:];]/, "", $2); print $2 }' "$ROOT/Config/Local.xcconfig" 2>/dev/null || true)"
[[ "$TEAM_ID" =~ ^[A-Z0-9]{10}$ ]] || { echo "Set DEVELOPMENT_TEAM in Config/Local.xcconfig (copy Config/Local.xcconfig.example)." >&2; exit 1; }

step() { printf '\n\033[1;34m▸ %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# ── Arguments ────────────────────────────────────────────────────────────────
VERSION="${1:-}"; shift || true
DRAFT=""; DRY_RUN=0; SKIP_TESTS=0
for arg in "$@"; do
  case "$arg" in
    --draft) DRAFT="--draft" ;;
    --dry-run) DRY_RUN=1 ;;
    --skip-tests) SKIP_TESTS=1 ;;
    *) fail "Unknown option: $arg" ;;
  esac
done
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || fail "Usage: scripts/release.sh <version, e.g. 1.0.0> [--draft] [--dry-run] [--skip-tests]"
TAG="v$VERSION"
BUILD_NUMBER="$(git rev-list --count HEAD)"

# ── Preflight ────────────────────────────────────────────────────────────────
step "Preflight"
[[ -z "$(git status --porcelain)" ]] || fail "Working tree has uncommitted changes."
if (( ! DRY_RUN )); then
  [[ "$(git branch --show-current)" == "main" ]] || fail "Release from main."
  git rev-parse -q --verify "refs/tags/$TAG" >/dev/null && fail "Tag $TAG already exists."
  gh auth status >/dev/null 2>&1 || fail "Run 'gh auth login' first."
  git fetch -q origin main
  [[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || fail "main isn't in sync with origin/main. Pull or push first."
fi
SIGN_ID="$(security find-identity -v -p codesigning | awk -v t="($TEAM_ID)" '/Developer ID Application/ && index($0, t) && !found { print $2; found = 1 }')"
[[ -n "$SIGN_ID" ]] || fail "No 'Developer ID Application' certificate for team $TEAM_ID in the Keychain."
xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1 \
  || fail "Notary profile '$NOTARY_PROFILE' not found. Run scripts/setup-notary.sh."
echo "Version $VERSION (build $BUILD_NUMBER)"

rm -rf "$BUILD"; mkdir -p "$BUILD"

# Sparkle's tools come with the Swift package.
xcodebuild -resolvePackageDependencies -project "$APP.xcodeproj" -scheme "$SCHEME" \
  -derivedDataPath "$BUILD/DerivedData" -quiet
SPARKLE_BIN="$BUILD/DerivedData/SourcePackages/artifacts/sparkle/Sparkle/bin"
[[ -x "$SPARKLE_BIN/generate_appcast" ]] || fail "Sparkle tools not found at $SPARKLE_BIN."
PLIST_KEY="$(/usr/libexec/PlistBuddy -c 'Print :SUPublicEDKey' Config/Info.plist)"
KEYCHAIN_KEY="$("$SPARKLE_BIN/generate_keys" --account "$SPARKLE_ACCOUNT" -p 2>/dev/null || true)"
[[ -n "$KEYCHAIN_KEY" ]] || fail "No Sparkle key '$SPARKLE_ACCOUNT' in the Keychain. Run scripts/setup-sparkle-keys.sh."
[[ "$PLIST_KEY" == "$KEYCHAIN_KEY" ]] || fail "SUPublicEDKey in Config/Info.plist doesn't match the Keychain key."

# ── Test ─────────────────────────────────────────────────────────────────────
if (( ! SKIP_TESTS )); then
  step "Running tests"
  xcodebuild test -project "$APP.xcodeproj" -scheme "$SCHEME" -destination 'platform=macOS' \
    -derivedDataPath "$BUILD/DerivedData" -quiet
fi

# ── Archive & export ─────────────────────────────────────────────────────────
step "Archiving"
xcodebuild archive -project "$APP.xcodeproj" -scheme "$SCHEME" -configuration Release \
  -destination 'generic/platform=macOS' -archivePath "$BUILD/$APP.xcarchive" \
  -derivedDataPath "$BUILD/DerivedData" -allowProvisioningUpdates -quiet \
  DEVELOPMENT_TEAM="$TEAM_ID" MARKETING_VERSION="$VERSION" CURRENT_PROJECT_VERSION="$BUILD_NUMBER"

step "Exporting with Developer ID"
sed "s/TEAM_ID_PLACEHOLDER/$TEAM_ID/" scripts/ExportOptions.plist > "$BUILD/ExportOptions.plist"
xcodebuild -exportArchive -archivePath "$BUILD/$APP.xcarchive" \
  -exportOptionsPlist "$BUILD/ExportOptions.plist" -exportPath "$BUILD/export" \
  -allowProvisioningUpdates -quiet
APP_PATH="$BUILD/export/$APP.app"

codesign --verify --deep --strict "$APP_PATH"
SIGNATURE="$(codesign -dv --verbose=2 "$APP_PATH" 2>&1)"
[[ "$SIGNATURE" == *"(runtime)"* ]] || fail "Hardened runtime is not enabled."
[[ "$SIGNATURE" == *"Authority=Developer ID Application"* ]] || fail "App isn't signed with Developer ID."

# ── Notarise the app ─────────────────────────────────────────────────────────
step "Notarising app"
ZIP="$BUILD/$APP-$VERSION.zip"
ditto -c -k --keepParent "$APP_PATH" "$BUILD/notarize.zip"
xcrun notarytool submit "$BUILD/notarize.zip" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$APP_PATH"
spctl -a -t exec -vv "$APP_PATH"
ditto -c -k --keepParent "$APP_PATH" "$ZIP"   # re-zip with the stapled ticket

# ── DMG ──────────────────────────────────────────────────────────────────────
step "Building DMG"
DMG="$BUILD/$APP-$VERSION.dmg"
STAGE="$BUILD/dmg"
mkdir -p "$STAGE"
cp -R "$APP_PATH" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "$APP" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" -quiet
codesign --sign "$SIGN_ID" --timestamp "$DMG"

step "Notarising DMG"
xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG"
spctl -a -t open --context context:primary-signature -vv "$DMG"

( cd "$BUILD" && shasum -a 256 "$(basename "$DMG")" "$(basename "$ZIP")" > SHA256SUMS.txt )

# Unversioned copies, so the website can link to .../releases/latest/download/LANscape.dmg.
LATEST_DMG="$BUILD/latest/$APP.dmg"
LATEST_ZIP="$BUILD/latest/$APP.zip"
mkdir -p "$BUILD/latest"
cp "$DMG" "$LATEST_DMG"
cp "$ZIP" "$LATEST_ZIP"

# Signs the zip with the Sparkle key and adds it to a copy of the appcast.
# Release notes (HTML, no <body>) are embedded in the update window.
make_appcast() {
  local notes_html="$1" dir="$BUILD/appcast"
  rm -rf "$dir"; mkdir -p "$dir"
  cp "$APPCAST" "$dir/appcast.xml"
  cp "$ZIP" "$dir/"
  printf '%s\n' "$notes_html" > "$dir/$APP-$VERSION.html"
  "$SPARKLE_BIN/generate_appcast" "$dir" --account "$SPARKLE_ACCOUNT" \
    --download-url-prefix "https://github.com/$REPO/releases/download/$TAG/" \
    --link "https://github.com/$REPO" \
    --full-release-notes-url "https://github.com/$REPO/releases" \
    --maximum-versions 10
  grep -q "sparkle:edSignature" "$dir/appcast.xml" || fail "Appcast has no EdDSA signature."
  grep -q "<sparkle:version>$BUILD_NUMBER</sparkle:version>" "$dir/appcast.xml" || fail "Appcast is missing build $BUILD_NUMBER."
}

if (( DRY_RUN )); then
  step "Generating appcast (local only)"
  make_appcast "<p>Dry run of $APP $VERSION.</p>"
  step "Dry run complete"
  echo "Artifacts in $BUILD:"; ls -1 "$DMG" "$ZIP" "$BUILD/SHA256SUMS.txt" "$BUILD/appcast/appcast.xml"
  exit 0
fi

# ── Tag & release ────────────────────────────────────────────────────────────
step "Tagging $TAG and publishing GitHub Release"
git tag -a "$TAG" -m "$APP $VERSION"
git push origin "$TAG"
gh release create "$TAG" "$DMG" "$ZIP" "$LATEST_DMG" "$LATEST_ZIP" "$BUILD/SHA256SUMS.txt" \
  --title "$APP $VERSION" --generate-notes --verify-tag $DRAFT
RELEASE_URL="$(gh release view "$TAG" --json url -q .url)"

if [[ -n "$DRAFT" ]]; then
  step "Released $TAG as a draft"
  echo "$RELEASE_URL"
  echo "The appcast was NOT updated: draft downloads aren't public. Publish a non-draft release to ship it to installed copies."
  exit 0
fi

# ── Appcast (after the download exists, so no one is offered a broken link) ─
step "Updating Sparkle appcast"
NOTES_MD="$(gh release view "$TAG" --json body -q .body)"
NOTES_HTML="$(gh api markdown -f text="$NOTES_MD" -f mode=gfm -f context="$REPO")"
make_appcast "$NOTES_HTML"
cp "$BUILD/appcast/appcast.xml" "$APPCAST"

step "Updating website version"
sed -E -i '' "s#(<span class=\"version\">)[^<]*(</span>)#\1$VERSION\2#g" "$SITE"
grep -q "<span class=\"version\">$VERSION</span>" "$SITE" || fail "Couldn't set the version in $SITE."

git add "$APPCAST" "$SITE"
git commit -q -m "Update appcast and website for $TAG"
git push -q origin main

step "Released $TAG"
echo "$RELEASE_URL"
echo "Appcast: https://jvanlint.github.io/LANscape/appcast.xml (GitHub Pages takes about a minute to refresh)"
echo "Website: https://jvanlint.github.io/LANscape/"
