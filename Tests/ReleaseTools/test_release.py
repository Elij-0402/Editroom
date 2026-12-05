import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
SPEC = importlib.util.spec_from_file_location('publisher', ROOT / 'scripts/publish-relay.py')
publisher = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(publisher)
TAG = 'zxq-cut-v1.3.0-1'
SHA = '1' * 40


class PublishTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.dist = self.root / 'dist'
        self.dist.mkdir()
        notes = self.root / 'docs/releases'
        notes.mkdir(parents=True)
        (notes / (TAG + '.md')).write_text('Version-specific release notes')
        self.metadata = {'source_commit': SHA, 'version': '1.3.0', 'build': '32', 'source_dirty': False}
        for name in publisher.ASSET_NAMES:
            (self.dist / name).write_text(name)
        (self.dist / 'build-info.json').write_text(json.dumps(self.metadata))
        self.checksums(self.dist)
        self.calls = []
        self.release = None
        self.tamper_upload = False
        self.published = self.root / 'published'
        self.published.mkdir()
        self.enterContext(patch.object(publisher, '__file__', str(self.root / 'scripts/publish-relay.py')))
        self.enterContext(patch.dict('os.environ', {'GH_REPO': 'Elij-0402/ZXQ-Cut', 'RELEASE_TAG': TAG}))
        self.enterContext(patch.object(publisher, 'gh', self.gh))
        self.enterContext(patch.object(publisher.subprocess, 'run', self.lookup))

    def checksums(self, folder):
        (folder / 'SHA256SUMS.txt').write_text(''.join(
            hashlib.sha256((folder / name).read_bytes()).hexdigest() + '  ' + name + '\n'
            for name in publisher.ASSET_NAMES if name != 'SHA256SUMS.txt'))

    def lookup(self, args, **kwargs):
        self.assertEqual(args[:2], ['gh', 'api'])
        self.calls.append(tuple(args))
        return subprocess.CompletedProcess(args, 0 if self.release else 1,
                                           json.dumps(self.release), '' if self.release else 'HTTP 404')

    def gh(self, *args):
        self.calls.append(args)
        if args[0] == 'api' and '/commits/' in args[1]:
            return SHA
        if args[:2] == ('release', 'download'):
            destination = Path(args[args.index('--dir') + 1])
            for path in self.published.iterdir():
                shutil.copy2(path, destination / path.name)
        elif args[:2] == ('release', 'create'):
            self.assertIn('--draft', args)
            self.release = {'draft': True}
        elif args[:2] == ('release', 'upload'):
            self.assertTrue(self.release['draft'])
            self.release['assets'] = [{'name': name, 'digest': 'sha256:' + hashlib.sha256((self.dist / name).read_bytes()).hexdigest()}
                                      for name in publisher.ASSET_NAMES]
            if self.tamper_upload:
                self.release['assets'][0]['digest'] = 'sha256:wrong'
        elif args[0] == 'api':
            return json.dumps(self.release)
        elif args[:2] == ('release', 'edit'):
            self.assertTrue(self.release['draft'])
            self.assertIn('--draft=false', args)
            self.release['draft'] = False
        else:
            self.fail(f'Unexpected command: {args}')
        return ''

    def mutations(self):
        return [args[1] for args in self.calls if args[0] == 'release' and args[1] in {'create', 'upload', 'edit'}]

    def test_publish_verifies_draft_before_publication(self):
        publisher.main()
        self.assertEqual(self.mutations(), ['create', 'upload', 'edit'])
        self.assertFalse(self.release['draft'])

    def test_partial_draft_can_be_retried(self):
        self.release = {'draft': True, 'assets': []}
        publisher.main()
        self.assertEqual(self.mutations(), ['upload', 'edit'])

    def test_uploaded_digest_mismatch_keeps_release_private(self):
        self.tamper_upload = True
        with self.assertRaisesRegex(SystemExit, 'Uploaded digest mismatch'):
            publisher.main()
        self.assertTrue(self.release['draft'])
        self.assertNotIn('edit', self.mutations())

    def test_public_release_rerun_preserves_original_assets(self):
        self.release = {'draft': False}
        for path in self.dist.iterdir():
            shutil.copy2(path, self.published / path.name)
        (self.dist / publisher.ASSET_NAMES[0]).write_bytes(b'rebuilt, different timestamps')
        self.checksums(self.dist)
        publisher.main()
        self.assertEqual(self.mutations(), [])

    def test_missing_checksum_rejected_before_network(self):
        (self.dist / 'SHA256SUMS.txt').write_text('')
        with self.assertRaisesRegex(SystemExit, 'Incomplete checksum'):
            publisher.main()
        self.assertEqual(self.calls, [])

    def test_corrupt_local_asset_rejected_before_network(self):
        (self.dist / publisher.ASSET_NAMES[0]).write_text('corrupt')
        with self.assertRaisesRegex(SystemExit, 'Checksum mismatch'):
            publisher.main()
        self.assertEqual(self.calls, [])

    def test_source_mismatch_prevents_upload(self):
        self.metadata['source_commit'] = '2' * 40
        (self.dist / 'build-info.json').write_text(json.dumps(self.metadata))
        self.checksums(self.dist)
        with self.assertRaisesRegex(SystemExit, 'source differs'):
            publisher.main()
        self.assertEqual(self.mutations(), [])

    def test_other_repository_refused(self):
        with patch.dict('os.environ', {'GH_REPO': 'robbietilton/Editroom'}):
            with self.assertRaisesRegex(SystemExit, 'Unexpected repository'):
                publisher.main()
        self.assertEqual(self.calls, [])

    def test_uncommitted_build_refused_before_network(self):
        for dirty in [True, None]:
            self.metadata['source_dirty'] = dirty
            (self.dist / 'build-info.json').write_text(json.dumps(self.metadata))
            self.checksums(self.dist)
            with self.assertRaisesRegex(SystemExit, 'uncommitted or unverifiable'):
                publisher.main()
            self.assertEqual(self.calls, [])

    def test_missing_source_or_licenses_refused_before_network(self):
        for name in ['ZXQ-Cut-licenses.zip', 'ffmpeg-9.1-corresponding-source.tar.gz']:
            path = self.dist / name
            original = path.read_bytes()
            path.unlink()
            with self.assertRaisesRegex(SystemExit, 'Missing distribution asset'):
                publisher.main()
            self.assertEqual(self.calls, [])
            path.write_bytes(original)


class ReleaseSourceTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        subprocess.run(['git', 'init', '-q', '-b', 'main', str(self.root)], check=True)
        self.git('config', 'user.name', 'Release test')
        self.git('config', 'user.email', 'test@example.invalid')
        project = self.root / 'Editroom.xcodeproj'
        project.mkdir()
        (project / 'project.pbxproj').write_text('MARKETING_VERSION = 1.3.0;\nCURRENT_PROJECT_VERSION = 32;\n')
        notes = self.root / 'docs/releases'
        notes.mkdir(parents=True)
        (notes / (TAG + '.md')).write_text('Release notes')
        self.git('add', '.')
        self.git('commit', '-qm', 'base')
        self.git('update-ref', 'refs/remotes/origin/main', 'HEAD')

    def git(self, *args):
        return subprocess.check_output(['git', '-C', str(self.root), *args], text=True)

    def validate(self, tag):
        return subprocess.run(['bash', str(ROOT / 'scripts/validate-release.sh'), tag],
                              cwd=self.root, capture_output=True, text=True)

    def test_merged_tag_is_accepted(self):
        self.git('tag', TAG)
        self.assertEqual(self.validate(TAG).returncode, 0)

    def test_unmerged_tag_is_rejected(self):
        self.git('checkout', '-qb', 'feature')
        (self.root / 'new-file').write_text('unmerged')
        self.git('add', '.')
        self.git('commit', '-qm', 'feature')
        self.git('tag', TAG)
        result = self.validate(TAG)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('must already be merged', result.stderr)

    def test_version_mismatch_is_rejected(self):
        self.git('tag', 'zxq-cut-v2.0.0-1')
        self.assertNotEqual(self.validate('zxq-cut-v2.0.0-1').returncode, 0)

    def test_invalid_tag_is_rejected(self):
        self.assertNotEqual(self.validate('../../main').returncode, 0)


if __name__ == '__main__':
    unittest.main()
