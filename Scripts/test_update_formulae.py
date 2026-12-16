"""Offline checks for incomplete releases, tampering, downgrades and idempotence."""
import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("updater", Path(__file__).with_name("update-formulae.py"))
updater = importlib.util.module_from_spec(spec)
spec.loader.exec_module(updater)


class ReleaseUpdateTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        root = Path(self.temp.name)
        (root / "Formula").mkdir()
        self.path = root / "Formula/bsa.rb"
        self.path.write_text((updater.ROOT / "Formula/bsa.rb").read_text())
        self.current = self.path.read_text()
        self.readme = root / "README.md"
        self.readme.write_text((updater.ROOT / "README.md").read_text())
        self.version = "99.0.0"
        self.base = "https://github.com/tadija/boy-scout-agent/releases/download/99.0.0/"
        self.data = {}
        assets = []
        manifest = []
        for platform in updater.PLATFORMS:
            filename = f"bsa-{self.version}-{platform}.tar.gz"
            payload = platform.encode()
            digest = hashlib.sha256(payload).hexdigest()
            self.data[self.base + filename] = payload
            assets.append({"name": filename, "browser_download_url": self.base + filename,
                           "digest": "sha256:" + digest})
            manifest.append(f"{digest}  {filename}")
        self.data[self.base + "SHA256SUMS"] = "\n".join(manifest).encode()
        assets.append({"name": "SHA256SUMS", "browser_download_url": self.base + "SHA256SUMS"})
        self.release = {"tag_name": self.version, "draft": False, "prerelease": False, "assets": assets}
        self.api = "https://api.github.com/repos/tadija/boy-scout-agent/releases/latest"
        self.root_patch = patch.object(updater, "ROOT", root)
        self.root_patch.start()
        self.addCleanup(self.root_patch.stop)

    def run_update(self):
        self.data[self.api] = json.dumps(self.release).encode()
        with patch.object(updater, "fetch", side_effect=lambda url, **kwargs: self.data[url]):
            return updater.update("bsa", "boy-scout-agent", "bsa")

    def test_update_and_idempotence(self):
        path, result = self.run_update()
        self.assertNotEqual(result, self.current)
        self.assertEqual(result.count('/download/99.0.0/'), 4)
        path.write_text(result)
        self.assertEqual(self.run_update()[1], result)

    def test_swift_agent_archive_rename_and_idempotence(self):
        path = self.path.with_name("swift-agent.rb")
        path.write_text(self.current.replace("boy-scout-agent", "swift-agent")
                        .replace("bsa-", "swift-agent-"))
        base = self.base.replace("boy-scout-agent", "swift-agent")
        assets = []
        data = {}
        manifest = []
        for platform in updater.PLATFORMS:
            filename = f"swag-{self.version}-{platform}.tar.gz"
            payload = platform.encode()
            digest = hashlib.sha256(payload).hexdigest()
            data[base + filename] = payload
            assets.append({"name": filename, "browser_download_url": base + filename})
            manifest.append(f"{digest}  {filename}")
        data[base + "SHA256SUMS"] = "\n".join(manifest).encode()
        assets.append({"name": "SHA256SUMS", "browser_download_url": base + "SHA256SUMS"})
        release = dict(self.release, assets=assets)
        data["https://api.github.com/repos/tadija/swift-agent/releases/latest"] = json.dumps(release).encode()
        with patch.object(updater, "fetch", side_effect=lambda url, **kwargs: data[url]):
            _, result = updater.update("swift-agent", "swift-agent", "swag")
            self.assertEqual(result.count("/swag-99.0.0-"), 4)
            path.write_text(result)
            self.assertEqual(updater.update("swift-agent", "swift-agent", "swag")[1], result)

    def test_aelab_release_readme_and_idempotence(self):
        self.assertEqual(updater.PROJECTS["aelab"], ("aelab", "aelab"))
        path = self.path.with_name("aelab.rb")
        path.write_text((Path(__file__).resolve().parents[1] / "Formula/aelab.rb").read_text())
        before = path.read_text()

        def convert(value):
            return value.replace("boy-scout-agent", "aelab").replace("bsa-", "aelab-")

        data = {convert(url): convert(payload.decode()).encode() for url, payload in self.data.items()}
        release = json.loads(convert(json.dumps(self.release)))
        data["https://api.github.com/repos/tadija/aelab/releases/latest"] = json.dumps(release).encode()
        with patch.object(updater, "PROJECTS", {"aelab": updater.PROJECTS["aelab"]}), \
             patch.object(updater, "fetch", side_effect=lambda url, **kwargs: data[url]):
            updater.main()
            updated = path.read_text()
            self.assertNotEqual(updated, before)
            self.assertEqual(updated.count("/aelab-99.0.0-"), 4)
            readme = self.readme.read_text()
            self.assertIn("[99.0.0](https://github.com/tadija/aelab/releases/tag/99.0.0)", readme)
            updater.main()
            self.assertEqual(path.read_text(), updated)
            self.assertEqual(self.readme.read_text(), readme)
            data[convert(self.base) + "aelab-99.0.0-linux-arm64.tar.gz"] = b"tampered"
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                updater.main()
            self.assertEqual(path.read_text(), updated)
            self.assertEqual(self.readme.read_text(), readme)

    def test_tampered_archive(self):
        self.data[self.base + "bsa-99.0.0-linux-arm64.tar.gz"] = b"tampered"
        with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
            self.run_update()
        self.assertEqual(self.path.read_text(), self.current)

    def test_readme_release_and_idempotence(self):
        self.data[self.api] = json.dumps(self.release).encode()
        output = self.path.parent.parent / "github-output"
        with patch.object(updater, "PROJECTS", {"bsa": ("boy-scout-agent", "bsa")}), \
             patch.dict(updater.os.environ, {"GITHUB_OUTPUT": str(output)}), \
             patch.object(updater, "fetch", side_effect=lambda url, **kwargs: self.data[url]):
            updater.main()
            self.assertEqual(output.read_text(), "releases<<RELEASES\n- bsa | 99.0.0\nRELEASES\n")
            output.write_text("")
            result = self.readme.read_text()
            self.assertIn("[99.0.0](https://github.com/tadija/boy-scout-agent/releases/tag/99.0.0)", result)
            self.assertIn("| `swift-agent` |", result)
            updater.main()
            self.assertEqual(self.readme.read_text(), result)
            self.assertEqual(output.read_text(), "releases<<RELEASES\n\nRELEASES\n")

    def test_invalid_readme_prevents_formula_writes(self):
        self.readme.write_text("Missing release table\n")
        version = self.current.split("/download/")[1].split("/")[0]
        changed = self.current.replace(version, self.version)
        with patch.object(updater, "update", return_value=(self.path, changed)):
            with self.assertRaisesRegex(ValueError, "Expected one README release entry"):
                updater.main()
        self.assertEqual(self.path.read_text(), self.current)
        self.assertEqual(self.readme.read_text(), "Missing release table\n")

    def test_missing_platform(self):
        self.release['assets'].pop(0)
        with self.assertRaises(KeyError):
            self.run_update()
        self.assertEqual(self.path.read_text(), self.current)

    def test_downgrade(self):
        self.release['tag_name'] = '0.0.1'
        with self.assertRaisesRegex(ValueError, 'Refusing downgrade'):
            self.run_update()

    def test_no_partial_writes(self):
        readme_before = self.readme.read_text()
        with patch.object(updater, "update", side_effect=[(self.path, "changed"), ValueError("incomplete")]):
            with self.assertRaisesRegex(ValueError, "incomplete"):
                updater.main()
        self.assertEqual(self.path.read_text(), self.current)
        self.assertEqual(self.readme.read_text(), readme_before)

    def test_prerelease(self):
        self.release['prerelease'] = True
        with self.assertRaisesRegex(ValueError, 'Unsupported release'):
            self.run_update()


if __name__ == '__main__':
    unittest.main()
