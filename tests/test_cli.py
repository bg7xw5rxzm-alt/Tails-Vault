import io
import unittest
from contextlib import redirect_stdout

from tails_vault.cli import main


class CliTests(unittest.TestCase):
    def test_list_lists_all_modules(self):
        output = io.StringIO()
        with redirect_stdout(output):
            result = main(["list"])
        self.assertEqual(result, 0)
        for module_id in ("cipherstick", "lethe", "moire", "moneromixer"):
            self.assertIn(module_id, output.getvalue())

    def test_info_shows_license_and_pinned_commit(self):
        output = io.StringIO()
        with redirect_stdout(output):
            result = main(["info", "moire"])
        text = output.getvalue()
        self.assertEqual(result, 0)
        self.assertIn("Pinned commit:", text)
        self.assertIn("MOIRE Source-Available Dual License", text)

    def test_no_command_prints_help(self):
        output = io.StringIO()
        with redirect_stdout(output):
            result = main([])
        self.assertEqual(result, 0)
        self.assertIn("usage:", output.getvalue())

    def test_install_prints_tails_installer_command(self):
        output = io.StringIO()
        with redirect_stdout(output):
            result = main(["install", "cipherstick"])
        self.assertEqual(result, 0)
        self.assertIn("./scripts/install-tails.sh cipherstick", output.getvalue())

    def test_start_prints_tails_start_command(self):
        output = io.StringIO()
        with redirect_stdout(output):
            result = main(["start", "moire"])
        self.assertEqual(result, 0)
        self.assertIn("./scripts/start-tails.sh moire", output.getvalue())
