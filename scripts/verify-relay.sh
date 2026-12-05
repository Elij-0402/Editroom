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
python3 - "$APP/Contents/Info.plist" "$DIST/build-info.json" "$ROOT" <<'PY'
import json
import plistlib
import subprocess
import sys

with open(sys.argv[1], 'rb') as source:
    info = plistlib.load(source)
with open(sys.argv[2]) as source:
    metadata = json.load(source)
for field, key in [('version', 'CFBundleShortVersionString'), ('build', 'CFBundleVersion'), ('bundle_id', 'CFBundleIdentifier')]:
    assert metadata[field] == info[key], f'Mismatched {field}'
revision = subprocess.check_output(['git', '-C', sys.argv[3], 'rev-parse', 'HEAD'], text=True).strip()
assert metadata['source_commit'] == revision, 'Package was built from another revision'
print(f"PASS: version {metadata['version']}, build {metadata['build']}, source {revision}")
PY
echo 'PASS: SHA-256, DMG integrity, ZIP integrity, packaged app signature, arm64, bundle identity and build metadata'
