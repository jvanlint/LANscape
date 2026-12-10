#!/usr/bin/env bash
# Builds, signs (Developer ID), notarises and publishes LANscape as a GitHub Release.
#
#   scripts/release.sh 1.0.0             # full release
#   scripts/release.sh 1.0.0 --draft     # GitHub release saved as a draft
#   scripts/release.sh 1.0.0 --dry-run   # build, sign, notarise; no tag or release
#   scripts/release.sh 1.0.0 --skip-tests
#
# One-time setup: scripts/setup-notary.sh
set -euo pipefail

APP="LANscape"
SCHEME="LANscape"
TEAM_ID="952LYY5FW2"
NOTARY_PROFILE="${NOTARY_PROFILE:-LANscape-notary}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/build"
cd "$ROOT"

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
fi
SIGN_ID="$(security find-identity -v -p codesigning | awk -v t="($TEAM_ID)" '/Developer ID Application/ && index($0, t) && !found { print $2; found = 1 }')"
[[ -n "$SIGN_ID" ]] || fail "No 'Developer ID Application' certificate for team $TEAM_ID in the Keychain."
xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1 \
  || fail "Notary profile '$NOTARY_PROFILE' not found. Run scripts/setup-notary.sh."
echo "Version $VERSION (build $BUILD_NUMBER)"

rm -rf "$BUILD"; mkdir -p "$BUILD"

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
  MARKETING_VERSION="$VERSION" CURRENT_PROJECT_VERSION="$BUILD_NUMBER"

step "Exporting with Developer ID"
xcodebuild -exportArchive -archivePath "$BUILD/$APP.xcarchive" \
  -exportOptionsPlist scripts/ExportOptions.plist -exportPath "$BUILD/export" \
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

if (( DRY_RUN )); then
  step "Dry run complete"
  echo "Artifacts in $BUILD:"; ls -1 "$DMG" "$ZIP" "$BUILD/SHA256SUMS.txt"
  exit 0
fi

# ── Tag & release ────────────────────────────────────────────────────────────
step "Tagging $TAG and publishing GitHub Release"
git tag -a "$TAG" -m "$APP $VERSION"
git push origin "$TAG"
gh release create "$TAG" "$DMG" "$ZIP" "$BUILD/SHA256SUMS.txt" \
  --title "$APP $VERSION" --generate-notes --verify-tag $DRAFT

step "Released $TAG"
gh release view "$TAG" --json url -q .url
