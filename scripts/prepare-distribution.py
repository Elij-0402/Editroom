#!/usr/bin/env python3
"""Stage corresponding source and offline licenses before packaging an app."""
import gzip
import json
from pathlib import Path
import tarfile
import zipfile
from distribution import ROOT, SOURCE_ASSET, LICENSE_ASSET, SOURCE_MEMBERS, license_members, verify_sources

verify_sources()
dist = ROOT / 'dist'
dist.mkdir(exist_ok=True)
with (dist / SOURCE_ASSET).open('wb') as output:
    with gzip.GzipFile(filename='', mode='wb', fileobj=output, mtime=0) as compressed:
        with tarfile.open(fileobj=compressed, mode='w') as archive:
            for relative in SOURCE_MEMBERS:
                path = ROOT / relative
                info = archive.gettarinfo(str(path), arcname='ffmpeg-source/' + relative)
                info.uid = info.gid = info.mtime = 0
                info.uname = info.gname = ''
                with path.open('rb') as source:
                    archive.addfile(info, source)
with zipfile.ZipFile(dist / LICENSE_ASSET, 'w', zipfile.ZIP_DEFLATED) as archive:
    for relative in license_members():
        archive.write(ROOT / relative, relative)
print('PASS: complete licenses and corresponding FFmpeg source staged')
