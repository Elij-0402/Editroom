"""Shared, offline checks for source provenance and distribution contents."""
import hashlib
import json
from pathlib import Path
import plistlib
import re
import shutil
import struct
import subprocess
import tarfile
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PRODUCT = json.loads((ROOT / 'product.json').read_text())
SOURCE_ASSET = 'ffmpeg-9.1-corresponding-source.tar.gz'
LICENSE_ASSET = 'ZXQ-Cut-licenses.zip'
SOURCE_MEMBERS = ['Vendor/ffmpeg/source/ffmpeg-9.1.tar.xz', 'Vendor/ffmpeg/source.json',
                  'Vendor/ffmpeg/configure-args.json', 'Vendor/ffmpeg/build-record.json',
                  'Vendor/ffmpeg/README.md', 'scripts/build-ffmpeg.sh', 'scripts/build-ffmpeg.py']


def license_members(root=ROOT):
    return ['LICENSE', 'NOTICE.md', 'THIRD_PARTY_NOTICES.md',
            *('Licenses/' + name for name in sorted(json.loads((root / 'licenses-manifest.json').read_text())))]


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source_fingerprint(root=ROOT):
    paths = []
    for folder in ['Editroom', 'Editroom.xcodeproj', 'Licenses', 'Vendor/ffmpeg', 'scripts', 'Tests']:
        paths.extend(p for p in (root / folder).rglob('*') if p.is_file()
                     and not any(part in {'__pycache__', 'xcuserdata', '.DS_Store'} for part in p.parts)
                     and p.suffix not in {'.pyc', '.xcuserstate'})
    paths.extend(root / name for name in ['Info.plist', 'Package.swift', 'Package.resolved', 'LICENSE',
                                         'NOTICE.md', 'THIRD_PARTY_NOTICES.md', 'licenses-manifest.json',
                                         'license-dependencies.json', 'product.json'])
    manifest = {str(p.relative_to(root)): sha256(p) for p in sorted(paths)}
    return hashlib.sha256(json.dumps(manifest, sort_keys=True).encode()).hexdigest()


def verify_sources(root=ROOT):
    dependencies = json.loads((root / 'license-dependencies.json').read_text())
    for file, expected in dependencies.items():
        pins = json.loads((root / file).read_text())['pins']
        actual = {pin['identity']: pin['state'] for pin in pins}
        if actual != expected:
            raise ValueError('Dependency lock changed; review and update full license notices: ' + file)
    licenses = json.loads((root / 'licenses-manifest.json').read_text())
    required = {'Editroom-MIT.txt', 'Sparkle-LICENSE.txt', 'TOMLKit-MIT.txt', 'tomlplusplus-MIT.txt',
                'utf8-decoder-LICENSE.txt', 'FFmpeg-COPYING.LGPLv2.1', 'FFmpeg-LICENSE.md',
                'NOTICE.md', 'THIRD_PARTY_NOTICES.md', 'index.html'}
    if set(licenses) != required:
        raise ValueError('Incomplete license manifest')
    for name, digest in licenses.items():
        if sha256(root / 'Licenses' / name) != digest:
            raise ValueError('License text mismatch: ' + name)
    if (root / 'LICENSE').read_bytes() != (root / 'Licenses/Editroom-MIT.txt').read_bytes():
        raise ValueError('Upstream MIT license differs from the bundled copy')
    for name in ['NOTICE.md', 'THIRD_PARTY_NOTICES.md']:
        if (root / name).read_bytes() != (root / 'Licenses' / name).read_bytes():
            raise ValueError('Bundled notice differs: ' + name)
    vendor = root / 'Vendor/ffmpeg'
    lock = json.loads((vendor / 'source.json').read_text())
    record = json.loads((vendor / 'build-record.json').read_text())
    if sha256(vendor / lock['source_archive']) != lock['source_sha256'] or record['source_sha256'] != lock['source_sha256']:
        raise ValueError('FFmpeg corresponding source checksum mismatch')
    for path, key in [(vendor / 'ffmpeg', 'binary_sha256'), (vendor / 'configure-args.json', 'configure_args_sha256'),
                      (root / 'scripts/build-ffmpeg.py', 'build_script_sha256')]:
        if sha256(path) != record[key]:
            raise ValueError('FFmpeg provenance mismatch: ' + path.name)
    args = json.loads((vendor / 'configure-args.json').read_text())
    if args != record['configure_args'] or lock['patches'] != record['patches'] or lock['version'] != record['version']:
        raise ValueError('FFmpeg build record differs from the pinned source/configuration')
    if record.get('minimum_macos') != '14.0':
        raise ValueError('FFmpeg deployment target differs from the application')
    if any(x in args for x in ['--enable-gpl', '--enable-nonfree', '--enable-version3']):
        raise ValueError('Unexpected FFmpeg licensing configuration')
    return licenses


def verify_auxiliary_archives(dist, root=ROOT):
    verify_sources(root)
    with tarfile.open(dist / SOURCE_ASSET, 'r:gz') as archive:
        members = archive.getmembers()
        if sorted(m.name for m in members) != sorted('ffmpeg-source/' + n for n in SOURCE_MEMBERS):
            raise ValueError('Corresponding-source archive inventory differs')
        for member in members:
            relative = member.name.removeprefix('ffmpeg-source/')
            if not member.isfile() or archive.extractfile(member).read() != (root / relative).read_bytes():
                raise ValueError('Corresponding-source archive content differs: ' + relative)
    with zipfile.ZipFile(dist / LICENSE_ASSET) as archive:
        if sorted(archive.namelist()) != sorted(license_members(root)):
            raise ValueError('License archive inventory differs')
        for relative in archive.namelist():
            if archive.read(relative) != (root / relative).read_bytes():
                raise ValueError('License archive content differs: ' + relative)


def canonical_unsigned_macho(data):
    # codesign removes its blob but preserves __LINKEDIT's former mapped size.
    # Normalize that size only. All load commands, offsets, symbols and code remain
    # part of the comparison; never ignore byte ranges containing executable code.
    result = bytearray(data)
    if len(data) < 32 or struct.unpack_from('<I', data)[0] != 0xFEEDFACF:
        raise ValueError('Expected a little-endian 64-bit Mach-O executable')
    ncmds, sizeofcmds = struct.unpack_from('<II', data, 16)
    offset = 32
    found = False
    for _ in range(ncmds):
        if offset + 8 > min(len(data), 32 + sizeofcmds):
            raise ValueError('Truncated Mach-O load command')
        command, size = struct.unpack_from('<II', data, offset)
        if size < 8 or offset + size > min(len(data), 32 + sizeofcmds):
            raise ValueError('Invalid Mach-O load command size')
        if command == 0x1D:
            raise ValueError('Signature must be removed before canonical comparison')
        if command == 0x19 and size >= 72 and data[offset + 8:offset + 24].rstrip(b'\0') == b'__LINKEDIT':
            vmsize, fileoff, filesize = struct.unpack_from('<QQQ', data, offset + 32)
            if found or fileoff + filesize != len(data) or vmsize < filesize:
                raise ValueError('Unexpected __LINKEDIT layout')
            struct.pack_into('<Q', result, offset + 32, (filesize + 0x3FFF) & ~0x3FFF)
            found = True
        offset += size
    if not found or offset != 32 + sizeofcmds:
        raise ValueError('Missing or invalid __LINKEDIT load commands')
    return bytes(result)


def verify_packaged_ffmpeg(app, root=ROOT):
    # Signing changes the executable. Compare copies with only signatures removed;
    # neither the recorded vendor binary nor the signed package is modified.
    with tempfile.TemporaryDirectory() as folder:
        copies = []
        for index, path in enumerate([root / 'Vendor/ffmpeg/ffmpeg', app / 'Contents/MacOS/ffmpeg']):
            target = Path(folder) / str(index)
            shutil.copyfile(path, target)
            subprocess.run(['/usr/bin/codesign', '--remove-signature', str(target)], check=True, capture_output=True)
            copies.append(canonical_unsigned_macho(target.read_bytes()))
        if copies[0] != copies[1]:
            raise ValueError('Bundled FFmpeg differs from the source-linked build')
    output = subprocess.check_output([str(app / 'Contents/MacOS/ffmpeg'), '-L'], text=True, stderr=subprocess.STDOUT)
    output = ' '.join(output.split())
    if 'GNU Lesser General Public License' not in output or 'version 2.1' not in output:
        raise ValueError('Unexpected bundled FFmpeg license')
    commands = subprocess.check_output(['/usr/bin/otool', '-l', str(app / 'Contents/MacOS/ffmpeg')], text=True)
    minimum = re.search(r'\bminos (\S+)', commands)
    if not minimum or minimum.group(1) != '14.0':
        raise ValueError('Bundled FFmpeg does not target macOS 14.0')


def verify_bundle(app, root=ROOT):
    licenses = verify_sources(root)
    info = plistlib.loads((app / 'Contents/Info.plist').read_bytes())
    for key, value in [('CFBundleName', PRODUCT['name']), ('CFBundleDisplayName', PRODUCT['name']),
                       ('CFBundleExecutable', PRODUCT['name']), ('CFBundleIdentifier', PRODUCT['bundle_id'])]:
        if info.get(key) != value:
            raise ValueError('Unexpected bundle identity: ' + key)
    if 'SUFeedURL' in info or 'SUPublicEDKey' in info or info.get('SUEnableAutomaticChecks') is not False:
        raise ValueError('Unexpected automatic update feed')
    if 'UTExportedTypeDeclarations' in info or info['CFBundleDocumentTypes'][0]['LSHandlerRank'] != 'Alternate':
        raise ValueError('Upstream project type must be imported, not owned')
    for name, digest in licenses.items():
        path = app / 'Contents/Resources/Licenses' / name
        if not path.is_file() or sha256(path) != digest:
            raise ValueError('Missing or changed bundled license: ' + name)
    if sha256(app / 'Contents/Resources/Base.mp4') != sha256(root / 'Editroom/Resources/Base.mp4'):
        raise ValueError('Engine base video changed during packaging')
    if not (app / 'Contents/Resources/AppIcon.icns').is_file():
        raise ValueError('Packaged application icon missing')
    return info
