#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"

(cd "$DIST" && shasum -a 256 -c SHA256SUMS.txt)
hdiutil verify "$DIST/ZXQ-Cut-macOS-arm64.dmg"
unzip -tq "$DIST/ZXQ-Cut-macOS-arm64.zip"

STAGE="$(mktemp -d)"
MOUNTED=0
cleanup() {
  if [[ "$MOUNTED" = 1 ]]; then
    hdiutil detach "$STAGE/mount" >/dev/null || { echo "Could not unmount $STAGE/mount; leaving verification files intact." >&2; return 1; }
  fi
  rm -rf "$STAGE"
}
trap cleanup EXIT
ditto -x -k "$DIST/ZXQ-Cut-macOS-arm64.zip" "$STAGE"
APP="$STAGE/ZXQ Cut.app"
mkdir "$STAGE/mount"
hdiutil attach -readonly -nobrowse -mountpoint "$STAGE/mount" "$DIST/ZXQ-Cut-macOS-arm64.dmg"
MOUNTED=1
codesign --verify --deep --strict "$APP"
codesign --verify --deep --strict "$STAGE/mount/ZXQ Cut.app"
lipo "$APP/Contents/MacOS/ZXQ Cut" -verify_arch arm64
test "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Contents/Info.plist")" = 'io.github.elij0402.EditroomRelay'
python3 - "$APP/Contents/Info.plist" "$DIST/build-info.json" "$ROOT" "$STAGE/mount" <<'PY'
import json
from pathlib import Path
import plistlib
import subprocess
import sys

sys.path.insert(0, str(Path(sys.argv[3]) / 'scripts'))
from distribution import verify_bundle, source_fingerprint, verify_auxiliary_archives, verify_packaged_ffmpeg, sha256
app = Path(sys.argv[1]).parent.parent
root = Path(sys.argv[3])
mount = Path(sys.argv[4])
verify_bundle(app, root)
verify_bundle(mount / 'ZXQ Cut.app', root)
verify_auxiliary_archives(Path(sys.argv[2]).parent, root)
verify_packaged_ffmpeg(app, root)

def inventory(bundle):
    return {str(p.relative_to(bundle)): ('symlink', str(p.readlink())) if p.is_symlink() else ('file', sha256(p))
            for p in bundle.rglob('*') if p.is_file() or p.is_symlink()}

assert inventory(app) == inventory(mount / 'ZXQ Cut.app'), 'DMG and ZIP contain different app contents'
assert (mount / 'Applications').is_symlink() and str((mount / 'Applications').readlink()) == '/Applications', 'Installer target missing'
assert sha256(mount / '.VolumeIcon.icns') == sha256(app / 'Contents/Resources/AppIcon.icns'), 'Installer icon differs from app icon'
assert not (mount / '.background').exists(), 'Unexpected installer background'

with open(sys.argv[1], 'rb') as source:
    info = plistlib.load(source)
with open(sys.argv[2]) as source:
    metadata = json.load(source)
for field, key in [('version', 'CFBundleShortVersionString'), ('build', 'CFBundleVersion'), ('bundle_id', 'CFBundleIdentifier')]:
    assert metadata[field] == info[key], f'Mismatched {field}'
revision = subprocess.check_output(['git', '-C', sys.argv[3], 'rev-parse', 'HEAD'], text=True).strip()
assert metadata['source_commit'] == revision, 'Package was built from another revision'
assert metadata['source_fingerprint'] == source_fingerprint(Path(sys.argv[3])), 'Build inputs changed since packaging'
print(f"PASS: version {metadata['version']}, build {metadata['build']}, source {revision}, dirty={metadata['source_dirty']}")
print('PASS: mounted DMG and ZIP app contents match; licenses, FFmpeg binary/source and installer icon verified')
PY
echo 'PASS: SHA-256, mounted DMG, ZIP integrity, both app signatures, arm64, bundle identity and build metadata'
