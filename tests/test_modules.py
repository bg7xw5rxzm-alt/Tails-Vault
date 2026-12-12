import unittest
from pathlib import Path

from tails_vault.modules import MODULES, get_module


class ModuleRegistryTests(unittest.TestCase):
    def test_expected_modules_are_registered(self):
        self.assertEqual(
            {module.id for module in MODULES},
            {"cipherstick", "lethe", "moire", "moneromixer"},
        )

    def test_every_module_has_pinned_commit_and_repository(self):
        for module in MODULES:
            self.assertTrue(module.repository.startswith("https://github.com/"))
            self.assertRegex(module.commit, r"^[0-9a-f]{40}$")

    def test_unknown_module_returns_none(self):
        self.assertIsNone(get_module("does-not-exist"))

    def test_vendored_modules_include_commit_provenance(self):
        root = Path(__file__).resolve().parents[1]
        for module_id in ("cipherstick", "moire", "moneromixer"):
            provenance = root / "vendor" / module_id / "VENDORED_COMMIT.txt"
            self.assertTrue(provenance.is_file())

    def test_moire_runtime_matches_installer_release_pin(self):
        module = get_module("moire")
        self.assertIsNotNone(module)
        self.assertEqual(module.release, "v4.0-release")
        self.assertEqual(
            module.release_commit,
            "19f823adda77b452df1205ca231a9cf363d7b717",
        )
        self.assertRegex(module.release_sha256, r"^[0-9a-f]{64}$")
