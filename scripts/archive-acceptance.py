#!/usr/bin/env python3
"""Archive only allowlisted acceptance outputs, excluding provider fixtures."""
import hashlib
import json
from pathlib import Path
import zipfile

from distribution import source_fingerprint


def archive_acceptance(root):
    evidence = root / 'build/acceptance'
    archive = root / 'dist/acceptance-evidence.zip'
    result = json.loads((evidence / 'magic-ui/results.json').read_text())
    if result.get('passed') is not True or not result.get('checks'):
        raise ValueError('Native acceptance did not pass; refusing to archive it for release')
    manifest = json.loads((evidence / 'magic-ui/source-manifest.json').read_text())
    metadata = json.loads((root / 'dist/build-info.json').read_text())
    current = source_fingerprint(root)
    if manifest.get('source_fingerprint') != current or metadata.get('source_fingerprint') != current:
        raise ValueError('Acceptance or package inputs changed; rerun acceptance and packaging')
    verification = (evidence / 'package-verification.log').read_text()
    if (f"source {metadata['source_commit']}, dirty=False" not in verification
            or 'PASS: mounted DMG and ZIP app contents match;' not in verification
            or metadata.get('source_dirty') is not False):
        raise ValueError('Passing package verification for this clean build is missing')
    snapshots = result.get('snapshots')
    if not isinstance(snapshots, list) or not snapshots:
        raise ValueError('Native acceptance snapshots are missing')
    for snapshot in snapshots:
        name = snapshot.get('file')
        if (not isinstance(name, str) or Path(name).name != name or not name.endswith('.png')
                or not (evidence / 'magic-ui' / name).is_file()):
            raise ValueError('Native acceptance snapshot is missing or invalid')
    files = sorted({p for pattern in ['*.log', 'magic-ui/*.log', 'magic-ui/*.json', 'magic-ui/*.png']
                    for p in evidence.glob(pattern) if p.is_file()})
    with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as output:
        for path in files:
            output.write(path, path.relative_to(evidence))
    checksums = root / 'dist/SHA256SUMS.txt'
    lines = [line for line in checksums.read_text().splitlines() if not line.endswith('  ' + archive.name)]
    lines.append(hashlib.sha256(archive.read_bytes()).hexdigest() + '  ' + archive.name)
    checksums.write_text('\n'.join(lines) + '\n')
    print(f'Archived {len(files)} verified evidence files for distribution')


if __name__ == '__main__':
    archive_acceptance(Path(__file__).resolve().parents[1])
