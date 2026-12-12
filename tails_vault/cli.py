"""Command-line entry point for Tails Vault."""

import argparse
import os
import shutil
import sys
import webbrowser
from pathlib import Path

from tails_vault import __version__
from tails_vault.modules import MODULES, get_module


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="tails-vault",
        description="Unified launcher and safety guide for Tails privacy modules.",
    )
    subparsers = parser.add_subparsers(dest="command")
    subparsers.add_parser("list", help="list available modules")
    subparsers.add_parser("doctor", help="check local prerequisites")

    info = subparsers.add_parser("info", help="show details for one module")
    info.add_argument("module", choices=[module.id for module in MODULES])

    open_parser = subparsers.add_parser("open", help="open a module repository")
    open_parser.add_argument("module", choices=[module.id for module in MODULES])

    install_parser = subparsers.add_parser(
        "install",
        help="print the Tails installer command for one module",
    )
    install_parser.add_argument(
        "module",
        choices=["cipherstick", "moire", "moneromixer"],
    )

    start_parser = subparsers.add_parser(
        "start",
        help="print the Tails start command for one module",
    )
    start_parser.add_argument(
        "module",
        choices=["cipherstick", "moire", "moneromixer"],
    )

    parser.add_argument("--version", action="version", version=f"%(prog)s {__version__}")
    return parser


def _print_module(module_id: str) -> None:
    module = get_module(module_id)
    if module is None:
        raise ValueError(f"unknown module: {module_id}")
    print(f"{module.name} ({module.id})")
    print(f"Repository: {module.repository}")
    print(f"Pinned commit: {module.commit}")
    print(f"Purpose: {module.purpose}")
    print(f"License: {module.license}")
    print(f"Risk: {module.risk}")
    print("Requirements:")
    for requirement in module.requirements:
        print(f"  - {requirement}")


def _is_tails() -> bool:
    try:
        os_release = Path("/etc/os-release").read_text(encoding="utf-8")
    except OSError:
        return False
    return "Tails" in os_release or os.uname().nodename == "amnesia"


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    if args.command is None:
        print(build_parser().format_help())
        return 0

    if args.command == "list":
        for module in MODULES:
            print(f"{module.id:<12} {module.name}")
        return 0

    if args.command == "info":
        _print_module(args.module)
        return 0

    if args.command == "open":
        module = get_module(args.module)
        if module is None:
            return 2
        print(f"Open upstream repository: {module.repository}")
        print(f"Review before use. Pinned commit: {module.commit}")
        if shutil.which("xdg-open"):
            webbrowser.open(module.repository)
        return 0

    if args.command == "install":
        print(f"./scripts/install-tails.sh {args.module}")
        return 0

    if args.command == "start":
        print(f"./scripts/start-tails.sh {args.module}")
        return 0

    if args.command == "doctor":
        tools = ("git", "python3", "torsocks", "qemu-system-x86_64")
        print("Tails Vault prerequisites:")
        for tool in tools:
            status = "found" if shutil.which(tool) else "missing"
            print(f"  {tool:<24} {status}")
        print(f"  is Tails:                 {'yes' if _is_tails() else 'no'}")
        return 0

    return 2


if __name__ == "__main__":
    raise SystemExit(main())
