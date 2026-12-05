#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${EDITROOM_BUILD_DIR:-$ROOT/build/relay}"
DIST="$ROOT/dist"
mkdir -p "$DIST"
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
python3 "$ROOT/scripts/prepare-distribution.py"

xcodebuild -project "$ROOT/Editroom.xcodeproj" -scheme Editroom -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath "$BUILD_DIR" \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CODE_SIGNING_ALLOWED=NO build

APP="$BUILD_DIR/Build/Products/Release/ZXQ Cut.app"
# Apple silicon executables need a signature. This is an ad-hoc signature, not notarization.
python3 - "$APP" "$ROOT" <<'PYVERIFY'
import sys
from pathlib import Path
sys.path.insert(0, str(Path(sys.argv[2]) / 'scripts'))
from distribution import verify_bundle
verify_bundle(Path(sys.argv[1]))
PYVERIFY
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$DIST/ZXQ-Cut-macOS-arm64.zip"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP" "$STAGE/ZXQ Cut.app"
ln -s /Applications "$STAGE/Applications"
cp "$APP/Contents/Resources/AppIcon.icns" "$STAGE/.VolumeIcon.icns"
xcrun SetFile -a C "$STAGE"
hdiutil create -ov -volname 'ZXQ Cut' -srcfolder "$STAGE" -fs HFS+ -format UDZO \
  "$DIST/ZXQ-Cut-macOS-arm64.dmg"
python3 - "$APP/Contents/Info.plist" "$DIST/build-info.json" "$ROOT" <<'PY'
import json
import plistlib
from pathlib import Path
import subprocess
import sys

sys.path.insert(0, str(Path(sys.argv[3]) / 'scripts'))
from distribution import source_fingerprint

with open(sys.argv[1], 'rb') as source:
    info = plistlib.load(source)
metadata = {
    'source_commit': subprocess.check_output(['git', '-C', sys.argv[3], 'rev-parse', 'HEAD'], text=True).strip(),
    'source_dirty': bool(subprocess.check_output(['git', '-C', sys.argv[3], 'status', '--porcelain'], text=True).strip()),
    'source_fingerprint': source_fingerprint(Path(sys.argv[3])),
    'version': info['CFBundleShortVersionString'],
    'build': info['CFBundleVersion'],
    'bundle_id': info['CFBundleIdentifier'],
    'architecture': 'arm64',
    'signing': 'ad-hoc; not Apple-notarized',
}
Path(sys.argv[2]).write_text(json.dumps(metadata, indent=2) + '\n')
PY
(cd "$DIST" && shasum -a 256 ZXQ-Cut-macOS-arm64.zip ZXQ-Cut-macOS-arm64.dmg build-info.json ZXQ-Cut-licenses.zip ffmpeg-9.1-corresponding-source.tar.gz > SHA256SUMS.txt)
