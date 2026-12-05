import importlib.util
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'scripts'))
import distribution


class DistributionTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        for name in ['Licenses', 'Vendor/ffmpeg']:
            shutil.copytree(ROOT / name, self.root / name)
        for name in ['LICENSE', 'NOTICE.md', 'THIRD_PARTY_NOTICES.md', 'licenses-manifest.json',
                     'scripts/build-ffmpeg.py', 'license-dependencies.json', 'Package.resolved',
                     'Editroom.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved']:
            target = self.root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / name, target)

    def test_locked_source_and_complete_license_texts_pass(self):
        distribution.verify_sources(self.root)

    def test_missing_license_is_rejected(self):
        (self.root / 'Licenses/TOMLKit-MIT.txt').unlink()
        with self.assertRaises((ValueError, FileNotFoundError)):
            distribution.verify_sources(self.root)

    def test_truncated_external_notices_are_rejected(self):
        p = self.root / 'Licenses/Sparkle-LICENSE.txt'
        p.write_text(p.read_text().split('EXTERNAL LICENSES')[0])
        with self.assertRaisesRegex(ValueError, 'License text mismatch'):
            distribution.verify_sources(self.root)

    def test_missing_or_changed_corresponding_source_is_rejected(self):
        (self.root / 'Vendor/ffmpeg/source/ffmpeg-9.1.tar.xz').write_bytes(b'wrong archive')
        with self.assertRaisesRegex(ValueError, 'source checksum'):
            distribution.verify_sources(self.root)

    def test_unrecorded_binary_change_is_rejected(self):
        (self.root / 'Vendor/ffmpeg/ffmpeg').write_bytes(b'unrecorded executable')
        with self.assertRaisesRegex(ValueError, 'provenance mismatch'):
            distribution.verify_sources(self.root)

    def test_dependency_update_without_license_review_is_rejected(self):
        path = self.root / 'Package.resolved'
        lock = json.loads(path.read_text())
        lock['pins'][0]['state']['revision'] = '0' * 40
        path.write_text(json.dumps(lock))
        with self.assertRaisesRegex(ValueError, 'Dependency lock changed'):
            distribution.verify_sources(self.root)

    def bundle(self):
        app = self.root / 'ZXQ Cut.app'
        resources = app / 'Contents/Resources'
        resources.mkdir(parents=True)
        shutil.copytree(self.root / 'Licenses', resources / 'Licenses')
        source = self.root / 'Editroom/Resources'
        source.mkdir(parents=True)
        (source / 'Base.mp4').write_bytes(b'engine fixture')
        (resources / 'Base.mp4').write_bytes(b'engine fixture')
        (resources / 'AppIcon.icns').write_bytes(b'icon fixture')
        info = {'CFBundleName': 'ZXQ Cut', 'CFBundleDisplayName': 'ZXQ Cut', 'CFBundleExecutable': 'ZXQ Cut',
                'CFBundleIdentifier': 'io.github.elij0402.EditroomRelay', 'SUEnableAutomaticChecks': False,
                'CFBundleDocumentTypes': [{'LSHandlerRank': 'Alternate'}]}
        (app / 'Contents/Info.plist').write_bytes(plistlib.dumps(info))
        return app, info

    def test_license_missing_in_packaged_app_is_rejected(self):
        app, _ = self.bundle()
        distribution.verify_bundle(app, self.root)
        (app / 'Contents/Resources/Licenses/Editroom-MIT.txt').unlink()
        with self.assertRaisesRegex(ValueError, 'Missing or changed bundled license'):
            distribution.verify_bundle(app, self.root)

    def test_upstream_update_feed_is_rejected(self):
        app, info = self.bundle()
        info['SUFeedURL'] = 'https://upstream.invalid/appcast.xml'
        (app / 'Contents/Info.plist').write_bytes(plistlib.dumps(info))
        with self.assertRaisesRegex(ValueError, 'automatic update feed'):
            distribution.verify_bundle(app, self.root)

    @unittest.skipUnless(sys.platform == 'darwin', 'Apple code signing is required')
    def test_resigned_ffmpeg_matches_but_changed_code_is_rejected(self):
        app = self.root / 'ZXQ Cut.app'
        executable = app / 'Contents/MacOS/ffmpeg'
        executable.parent.mkdir(parents=True)
        shutil.copy2(self.root / 'Vendor/ffmpeg/ffmpeg', executable)
        sign = ['codesign', '--force', '--sign', '-', '--identifier', 'zxq-test.ffmpeg', str(executable)]
        subprocess.run(sign, check=True, capture_output=True)
        distribution.verify_packaged_ffmpeg(app, self.root)
        data = bytearray(executable.read_bytes())
        data[4096] ^= 1
        executable.write_bytes(data)
        subprocess.run(sign, check=True, capture_output=True)
        with self.assertRaisesRegex(ValueError, 'differs from the source-linked build'):
            distribution.verify_packaged_ffmpeg(app, self.root)

    def test_incompatible_ffmpeg_deployment_target_is_rejected(self):
        path = self.root / 'Vendor/ffmpeg/build-record.json'
        record = json.loads(path.read_text())
        record['minimum_macos'] = '26.0'
        path.write_text(json.dumps(record))
        with self.assertRaisesRegex(ValueError, 'deployment target'):
            distribution.verify_sources(self.root)


if __name__ == '__main__':
    unittest.main()
