import unittest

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
