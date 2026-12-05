import importlib.util
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch
import zipfile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'scripts'))
SPEC = importlib.util.spec_from_file_location('archive_acceptance', ROOT / 'scripts/archive-acceptance.py')
archiver = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(archiver)


class AcceptanceArchiveTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.evidence = self.root / 'build/acceptance'
        self.ui = self.evidence / 'magic-ui'
        self.ui.mkdir(parents=True)
        self.dist = self.root / 'dist'
        self.dist.mkdir()
        self.result = {'passed': True, 'checks': ['Engine exports a clip'],
                       'snapshots': [{'file': 'editor.png'}]}
        self.write_result()
        (self.ui / 'editor.png').write_bytes(b'fixture screenshot')
        (self.ui / 'source-manifest.json').write_text(json.dumps({'source_fingerprint': 'current'}))
        (self.dist / 'build-info.json').write_text(json.dumps({
            'source_commit': 'a' * 40, 'source_fingerprint': 'current', 'source_dirty': False}))
        (self.evidence / 'package-verification.log').write_text(
            'PASS: version 1.3.0, build 32, source ' + 'a' * 40 + ', dirty=False\n'
            'PASS: mounted DMG and ZIP app contents match; licenses verified\n')
        (self.dist / 'SHA256SUMS.txt').write_text('')
        self.enterContext(patch.object(archiver, 'source_fingerprint', return_value='current'))

    def write_result(self):
        (self.ui / 'results.json').write_text(json.dumps(self.result))

    def test_passed_evidence_is_archived_without_provider_fixtures(self):
        fixture = self.ui / 'fixtures'
        fixture.mkdir()
        (fixture / 'config.toml').write_text('fixture, never distribute')
        archiver.archive_acceptance(self.root)
        with zipfile.ZipFile(self.dist / 'acceptance-evidence.zip') as archive:
            self.assertIn('magic-ui/editor.png', archive.namelist())
            self.assertFalse(any('fixtures' in path for path in archive.namelist()))
        self.assertIn('  acceptance-evidence.zip', (self.dist / 'SHA256SUMS.txt').read_text())

    def test_failed_acceptance_does_not_replace_existing_archive(self):
        archive = self.dist / 'acceptance-evidence.zip'
        archive.write_bytes(b'previous valid archive')
        self.result['passed'] = False
        self.write_result()
        with self.assertRaisesRegex(ValueError, 'did not pass'):
            archiver.archive_acceptance(self.root)
        self.assertEqual(archive.read_bytes(), b'previous valid archive')

    def test_changed_source_or_missing_fingerprint_rejects_old_acceptance(self):
        for record in [{'source_fingerprint': 'old'}, {}]:
            with self.subTest(record=record):
                (self.ui / 'source-manifest.json').write_text(json.dumps(record))
                with self.assertRaisesRegex(ValueError, 'inputs changed'):
                    archiver.archive_acceptance(self.root)

    def test_package_from_other_inputs_is_rejected(self):
        path = self.dist / 'build-info.json'
        record = json.loads(path.read_text())
        record['source_fingerprint'] = 'other'
        path.write_text(json.dumps(record))
        with self.assertRaisesRegex(ValueError, 'inputs changed'):
            archiver.archive_acceptance(self.root)

    def test_failed_or_unrelated_package_verification_is_rejected(self):
        for log in ['FAIL: package verification',
                    'PASS: source ' + 'b' * 40 + ', dirty=False\n'
                    'PASS: mounted DMG and ZIP app contents match;']:
            with self.subTest(log=log):
                (self.evidence / 'package-verification.log').write_text(log)
                with self.assertRaisesRegex(ValueError, 'verification'):
                    archiver.archive_acceptance(self.root)

    def test_missing_snapshot_is_rejected(self):
        (self.ui / 'editor.png').unlink()
        with self.assertRaisesRegex(ValueError, 'snapshot'):
            archiver.archive_acceptance(self.root)


if __name__ == '__main__':
    unittest.main()
