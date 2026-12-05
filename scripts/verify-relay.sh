#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"

(cd "$DIST" && shasum -a 256 -c SHA256SUMS.txt)
hdiutil verify "$DIST/Editroom-Relay-macOS-arm64.dmg"
unzip -tq "$DIST/Editroom-Relay-macOS-arm64.zip"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ditto -x -k "$DIST/Editroom-Relay-macOS-arm64.zip" "$STAGE"
APP="$STAGE/Editroom Relay.app"
codesign --verify --deep --strict "$APP"
lipo "$APP/Contents/MacOS/Editroom Relay" -verify_arch arm64
test "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Contents/Info.plist")" = 'io.github.elij0402.EditroomRelay'
echo 'PASS: SHA-256, DMG integrity, ZIP integrity, packaged app signature, arm64 and bundle identity'
