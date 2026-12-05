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
python3 - "$APP/Contents/Info.plist" "$DIST/build-info.json" "$ROOT" <<'PY'
import json
import plistlib
from pathlib import Path
import subprocess
import sys

with open(sys.argv[1], 'rb') as source:
    info = plistlib.load(source)
metadata = {
    'source_commit': subprocess.check_output(['git', '-C', sys.argv[3], 'rev-parse', 'HEAD'], text=True).strip(),
    'version': info['CFBundleShortVersionString'],
    'build': info['CFBundleVersion'],
    'bundle_id': info['CFBundleIdentifier'],
    'architecture': 'arm64',
    'signing': 'ad-hoc; not Apple-notarized',
}
Path(sys.argv[2]).write_text(json.dumps(metadata, indent=2) + '\n')
PY
(cd "$DIST" && shasum -a 256 Editroom-Relay-macOS-arm64.zip Editroom-Relay-macOS-arm64.dmg build-info.json > SHA256SUMS.txt)
