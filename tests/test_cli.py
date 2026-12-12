import io
import subprocess
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import patch

from tails_vault.cli import main

REPO_ROOT = Path(__file__).resolve().parents[1]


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
        self.assertIn("Runtime release: v4.0-release", text)

    def test_no_command_prints_help(self):
        output = io.StringIO()
        with redirect_stdout(output):
            result = main([])
        self.assertEqual(result, 0)
        self.assertIn("usage:", output.getvalue())

    @patch("tails_vault.cli.subprocess.run")
    def test_install_runs_tails_installer(self, run):
        run.return_value.returncode = 0
        self.assertEqual(main(["install", "cipherstick"]), 0)
        command = run.call_args.args[0]
        self.assertTrue(command[0].endswith("scripts/install-tails.sh"))
        self.assertEqual(command[1], "cipherstick")

    @patch("tails_vault.cli.subprocess.run")
    def test_start_runs_tails_launcher(self, run):
        run.return_value.returncode = 0
        self.assertEqual(main(["start", "moire"]), 0)
        command = run.call_args.args[0]
        self.assertTrue(command[0].endswith("scripts/start-tails.sh"))
        self.assertEqual(command[1], "moire")

    def test_tails_installer_help_is_available(self):
        result = subprocess.run(
            [str(REPO_ROOT / "scripts/install-tails.sh"), "--help"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0)
        self.assertIn("Usage:", result.stdout)

    def test_root_installer_help_is_available(self):
        result = subprocess.run(
            [str(REPO_ROOT / "install.sh"), "--help"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0)
        self.assertIn("one-command installer", result.stdout)

    def test_unknown_module_is_rejected(self):
        result = subprocess.run(
            [str(REPO_ROOT / "scripts/install-tails.sh"), "unknown"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 2)
        self.assertIn("Unsupported module", result.stderr)

    def test_installer_refuses_non_tails_host(self):
        result = subprocess.run(
            [str(REPO_ROOT / "scripts/install-tails.sh"), "cipherstick"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Tails OS is required", result.stderr)

    def test_root_installer_refuses_non_tails_host(self):
        result = subprocess.run(
            [str(REPO_ROOT / "install.sh"), "all"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Tails OS is required", result.stderr)

    def test_installer_helpers_run_in_isolated_temporary_paths(self):
        result = subprocess.run(
            ["bash", str(REPO_ROOT / "tests/test_installer.sh")],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
