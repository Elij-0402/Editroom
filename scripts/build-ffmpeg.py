#!/usr/bin/env python3
"""Rebuild FFmpeg from the exact source archive distributed with ZXQ Cut."""
import hashlib
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import tempfile

ROOT = Path(__file__).resolve().parents[1]
VENDOR = ROOT / 'Vendor/ffmpeg'


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    lock = json.loads((VENDOR / 'source.json').read_text())
    if sys.argv[1:] and sys.argv[1:] != [lock['version']]:
        raise SystemExit('Update and review source.json and the source archive before changing FFmpeg versions')
    archive = VENDOR / lock['source_archive']
    if digest(archive) != lock['source_sha256']:
        raise SystemExit('FFmpeg source archive checksum mismatch')
    args = json.loads((VENDOR / 'configure-args.json').read_text())
    if any(x in args for x in ['--enable-gpl', '--enable-nonfree', '--enable-version3']):
        raise SystemExit('Unexpected license-changing FFmpeg configuration')
    env = os.environ.copy()
    if not env.get('DEVELOPER_DIR') and Path('/Applications/Xcode.app/Contents/Developer').exists():
        env['DEVELOPER_DIR'] = '/Applications/Xcode.app/Contents/Developer'
    with tempfile.TemporaryDirectory(prefix='zxq-ffmpeg-') as temporary:
        work = Path(temporary)
        with tarfile.open(archive, 'r:xz') as source:
            for member in source.getmembers():
                if member.name.startswith('/') or '..' in Path(member.name).parts or member.issym() or member.islnk():
                    raise SystemExit('Unsafe FFmpeg source archive entry')
            source.extractall(work)
        build = work / 'build'
        build.mkdir()
        subprocess.run([f'../ffmpeg-{lock["version"]}/configure', *args], cwd=build, env=env, check=True)
        subprocess.run(['make', '-j', str(min(os.cpu_count() or 2, 8)), 'ffmpeg'], cwd=build, env=env, check=True)
        binary = build / 'ffmpeg'
        version = subprocess.check_output([str(binary), '-version'], text=True, stderr=subprocess.STDOUT)
        license_text = subprocess.check_output([str(binary), '-L'], text=True, stderr=subprocess.STDOUT)
        if not version.startswith('ffmpeg version ' + lock['version'] + ' ') or 'Lesser General Public License' not in license_text:
            raise SystemExit('Unexpected FFmpeg version or license')
        if b'/Users/' in binary.read_bytes() or str(work).encode() in binary.read_bytes():
            raise SystemExit('Private build path found in FFmpeg executable')
        linked = subprocess.check_output(['otool', '-L', str(binary)], text=True).splitlines()[1:]
        if any(not line.strip().startswith(('/usr/lib/', '/System/Library/')) for line in linked):
            raise SystemExit('Unexpected non-system FFmpeg dynamic dependency')
        load_commands = subprocess.check_output(['otool', '-l', str(binary)], text=True)
        minimum = re.search(r'\bminos (\S+)', load_commands)
        if not minimum or minimum.group(1) != '14.0':
            raise SystemExit('FFmpeg must support the application deployment target macOS 14.0')
        shutil.copy2(binary, VENDOR / 'ffmpeg')
        (VENDOR / 'VERSION').write_text(lock['version'] + '\n')
        record = {
            'version': lock['version'], 'source_sha256': lock['source_sha256'],
            'binary_sha256': digest(VENDOR / 'ffmpeg'), 'patches': lock['patches'],
            'configure_args': args, 'configure_args_sha256': digest(VENDOR / 'configure-args.json'),
            'build_script_sha256': digest(Path(__file__)),
            'compiler': subprocess.check_output(['xcrun', 'clang', '--version'], text=True, env=env).splitlines()[0],
            'xcode': subprocess.check_output(['xcodebuild', '-version'], text=True, env=env).strip(),
            'minimum_macos': minimum.group(1),
            'dynamic_dependencies': [line.strip().split(' (')[0] for line in linked],
            'version_output': version.strip(),
        }
        (VENDOR / 'build-record.json').write_text(json.dumps(record, indent=2) + '\n')
        print('PASS: pinned source rebuilt; binary, source, configuration and toolchain recorded')


if __name__ == '__main__':
    main()
