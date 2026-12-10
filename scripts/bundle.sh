#!/bin/bash
# Builds macshot.app from source with the Command Line Tools (no Xcode needed) and signs it.
#
# Environment:
#   MACSHOT_SIGN_IDENTITY  Override the shared local signing identity. See README for ad-hoc builds.
#   APP_DIR                Output path. Default: build/macshot.app
#   SWIFT                  Swift executable. Default: swift
#   SWIFT_FLAGS            Extra flags for swift build, for example -Xswiftc -warnings-as-errors
set -euo pipefail

cd "$(dirname "$0")/.."
APP_DIR=${APP_DIR:-build/macshot.app}
SWIFT=${SWIFT:-swift}
IDENTITY=${MACSHOT_SIGN_IDENTITY:-"Gilad Peleg Local Signing"}

# Release keychains may not have user trust. codesign checks explicit overrides when signing.
if [ -z "${MACSHOT_SIGN_IDENTITY:-}" ] && ! security find-identity -v -p codesigning | grep -Fq -- "$IDENTITY"; then
  echo "error: no valid signing identity: $IDENTITY" >&2
  echo "Import the signing identity from your backup, then run make signing-identity." >&2
  exit 1
fi

VERSION=$(tr -d '[:space:]' < VERSION)
BUILD=$(git rev-list --count HEAD 2>/dev/null || echo 1)
COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo unknown)
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
  COMMIT="$COMMIT-dirty"
fi

echo "==> Building macshot $VERSION ($BUILD, $COMMIT)"
# Use the same build options to locate the binary that we package.
# SWIFT_FLAGS holds several words, so it is not quoted.
BUILD_ARGS=(--configuration release --arch arm64 --product macshot)
# shellcheck disable=SC2206
BUILD_ARGS+=(${SWIFT_FLAGS:-})
"$SWIFT" build "${BUILD_ARGS[@]}"
BIN_DIR=$("$SWIFT" build "${BUILD_ARGS[@]}" --show-bin-path)

echo "==> Assembling $APP_DIR"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$BIN_DIR/macshot" "$APP_DIR/Contents/MacOS/macshot"
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" -e "s/__COMMIT__/$COMMIT/" \
  Resources/Info.plist > "$APP_DIR/Contents/Info.plist"
plutil -lint -s "$APP_DIR/Contents/Info.plist"
printf 'APPL????' > "$APP_DIR/Contents/PkgInfo"
iconutil --convert icns --output "$APP_DIR/Contents/Resources/AppIcon.icns" Resources/AppIcon.iconset
cp Resources/StatusBarIcon.png Resources/StatusBarIcon@2x.png Resources/PermissionsGuide.png \
  "$APP_DIR/Contents/Resources/"

echo "==> Signing with identity: $IDENTITY"
codesign --force --options runtime --timestamp=none \
  --entitlements Resources/macshot.entitlements \
  --sign "$IDENTITY" "$APP_DIR"
codesign --verify --strict --verbose=2 "$APP_DIR"
echo "==> Done: $APP_DIR"
