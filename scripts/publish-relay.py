#!/usr/bin/env python3
"""Publish verified assets via a draft; never replace an existing public release."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile


def gh(*args):
    return subprocess.check_output(['gh', *args], text=True)


ASSET_NAMES = ['ZXQ-Cut-macOS-arm64.dmg', 'ZXQ-Cut-macOS-arm64.zip',
               'build-info.json', 'acceptance-evidence.zip', 'ZXQ-Cut-licenses.zip',
               'ffmpeg-9.1-corresponding-source.tar.gz', 'SHA256SUMS.txt']


def verify_files(folder):
    for name in ASSET_NAMES:
        if not (folder / name).is_file():
            raise SystemExit(f'Missing distribution asset: {name}')
    expected = set(ASSET_NAMES) - {'SHA256SUMS.txt'}
    seen = set()
    for line in (folder / 'SHA256SUMS.txt').read_text().splitlines():
        parts = line.split(None, 1)
        if len(parts) != 2:
            raise SystemExit('Invalid checksum manifest')
        digest, name = parts
        if name not in expected or name in seen or not re.fullmatch(r'[0-9a-f]{64}', digest):
            raise SystemExit('Unexpected checksum entry')
        if hashlib.sha256((folder / name).read_bytes()).hexdigest() != digest:
            raise SystemExit(f'Checksum mismatch: {name}')
        seen.add(name)
    if seen != expected:
        raise SystemExit('Incomplete checksum manifest')


def main():
    repo = os.environ['GH_REPO']
    tag = os.environ['RELEASE_TAG']
    if repo != 'Elij-0402/ZXQ-Cut' or not re.fullmatch(r'zxq-cut-v\d+\.\d+\.\d+-[1-9]\d*', tag):
        raise SystemExit('Unexpected repository or release tag')
    root = Path(__file__).resolve().parents[1]
    dist = root / 'dist'
    names = ASSET_NAMES
    verify_files(dist)
    metadata = json.loads((dist / 'build-info.json').read_text())
    if metadata.get('source_dirty') is not False:
        raise SystemExit('Refusing to publish an uncommitted or unverifiable build')
    revision = gh('api', f'repos/{repo}/commits/{tag}', '--jq', '.sha').strip()
    if metadata['source_commit'] != revision:
        raise SystemExit('Package source differs from release tag')
    if re.fullmatch(r'zxq-cut-v(\d+\.\d+\.\d+)-[1-9]\d*', tag).group(1) != metadata['version']:
        raise SystemExit('Package version differs from release tag')
    notes = root / f'docs/releases/{tag}.md'
    if not notes.is_file():
        raise SystemExit('Missing version-specific release notes')
    result = subprocess.run(['gh', 'api', f'repos/{repo}/releases/tags/{tag}'], capture_output=True, text=True)
    release = None
    if result.returncode == 0:
        release = json.loads(result.stdout)
    elif 'HTTP 404' not in result.stderr:
        raise SystemExit(result.stderr)
    if release and not release['draft']:
        # Rebuilds may change ZIP/DMG bytes. Preserve the original publication.
        with tempfile.TemporaryDirectory() as folder:
            gh('release', 'download', tag, '--repo', repo, '--dir', folder)
            existing = Path(folder)
            verify_files(existing)
            if json.loads((existing / 'build-info.json').read_text()) != metadata:
                raise SystemExit('Published metadata differs; never overwrite a public release')
        print('PASS: existing public release verified; all assets preserved')
        return
    if release is None:
        gh('release', 'create', tag, '--repo', repo, '--verify-tag', '--draft',
           '--title', f"ZXQ Cut {metadata['version']} · 独立品牌与许可完整分发", '--notes-file', str(notes))
    # Only an unpublished draft may replace assets after a partial upload failure.
    gh('release', 'upload', tag, '--repo', repo, '--clobber', *(str(dist / name) for name in names))
    uploaded = json.loads(gh('api', f'repos/{repo}/releases/tags/{tag}'))
    if not uploaded['draft']:
        raise SystemExit('Release left draft state before verification')
    assets = {asset['name']: asset for asset in uploaded['assets']}
    for name in names:
        digest = 'sha256:' + hashlib.sha256((dist / name).read_bytes()).hexdigest()
        if assets.get(name, {}).get('digest') != digest:
            raise SystemExit(f'Uploaded digest mismatch: {name}')
    gh('release', 'edit', tag, '--repo', repo, '--draft=false', '--latest')
    print(f'Published {tag} with verified packages and acceptance evidence')


if __name__ == '__main__':
    main()
