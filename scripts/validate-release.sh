#!/bin/bash
set -euo pipefail

RELEASE_TAG="${1:?Usage: validate-release.sh zxq-cut-vVERSION-N}"
[[ "$RELEASE_TAG" =~ ^zxq-cut-v[0-9]+\.[0-9]+\.[0-9]+-[1-9][0-9]*$ ]] || {
  echo 'Invalid ZXQ Cut release tag.' >&2
  exit 1
}
git check-ref-format "refs/tags/$RELEASE_TAG"
RELEASE_SHA="$(git rev-parse --verify "refs/tags/$RELEASE_TAG^{commit}")"
test "$RELEASE_SHA" = "$(git rev-parse HEAD)"
git merge-base --is-ancestor "$RELEASE_SHA" refs/remotes/origin/main || {
  echo 'Release commit must already be merged into origin/main.' >&2
  exit 1
}
python3 - "$RELEASE_TAG" <<'PY'
from pathlib import Path
import re
import sys

version = re.fullmatch(r'zxq-cut-v(\d+\.\d+\.\d+)-[1-9]\d*', sys.argv[1]).group(1)
project = Path('Editroom.xcodeproj/project.pbxproj').read_text()
versions = re.findall(r'MARKETING_VERSION = ([^;]+);', project)
assert versions and set(versions) == {version}, 'Tag and application version differ'
builds = re.findall(r'CURRENT_PROJECT_VERSION = ([^;]+);', project)
assert builds and len(set(builds)) == 1 and int(builds[0]) > 0, 'Inconsistent build number'
assert Path(f'docs/releases/{sys.argv[1]}.md').is_file(), 'Release notes are missing'
print(f'PASS: merged release source, version {version}, build {builds[0]}')
PY
