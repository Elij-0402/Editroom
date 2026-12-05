#!/usr/bin/env python3
"""Archive only allowlisted acceptance outputs, excluding provider fixtures."""
import hashlib
from pathlib import Path
import zipfile

root = Path(__file__).resolve().parents[1]
evidence = root / 'build/acceptance'
archive = root / 'dist/acceptance-evidence.zip'
files = sorted({p for pattern in ['*.log', 'magic-ui/*.log', 'magic-ui/*.json', 'magic-ui/*.png']
                for p in evidence.glob(pattern) if p.is_file()})
assert (evidence / 'magic-ui/results.json') in files, 'UI acceptance result missing'
assert (evidence / 'package-verification.log') in files, 'Package verification missing'
with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as output:
    for path in files:
        output.write(path, path.relative_to(evidence))
checksums = root / 'dist/SHA256SUMS.txt'
lines = [line for line in checksums.read_text().splitlines() if not line.endswith('  ' + archive.name)]
lines.append(hashlib.sha256(archive.read_bytes()).hexdigest() + '  ' + archive.name)
checksums.write_text('\n'.join(lines) + '\n')
print(f'Archived {len(files)} evidence files for distribution')
