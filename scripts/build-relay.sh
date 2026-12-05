#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${EDITROOM_BUILD_DIR:-$ROOT/build/relay}"
DIST="$ROOT/dist"
mkdir -p "$DIST"

xcodebuild -project "$ROOT/Editroom.xcodeproj" -scheme Editroom -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath "$BUILD_DIR" \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO build

APP="$BUILD_DIR/Build/Products/Release/Editroom Relay.app"
# Apple silicon executables need a signature. This is an ad-hoc signature, not notarization.
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$DIST/Editroom-Relay-macOS-arm64.zip"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP" "$STAGE/Editroom Relay.app"
ln -s /Applications "$STAGE/Applications"
hdiutil create -ov -volname 'Editroom Relay' -srcfolder "$STAGE" -format UDZO \
  "$DIST/Editroom-Relay-macOS-arm64.dmg"
(cd "$DIST" && shasum -a 256 Editroom-Relay-macOS-arm64.zip Editroom-Relay-macOS-arm64.dmg > SHA256SUMS.txt)
