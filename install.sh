#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT_DIR/scripts/lib/paths.sh"
PERSISTENT_ROOT="/live/persistence/TailsData_unlocked/Persistent"
MODULES=(cipherstick moire moneromixer)

usage() {
  cat <<'EOF'
Tails Vault one-command installer

Usage:
  ./install.sh                  Show the interactive install menu
  ./install.sh cipherstick      Install CipherStick
  ./install.sh moire            Install MOIRÉ
  ./install.sh moneromixer      Install MoneroMixer
  ./install.sh all              Install all supported modules
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

if [[ ! -f /etc/os-release ]] || ! grep -qiE '^(ID|NAME|TAILS_PRODUCT_NAME)=.*tails' /etc/os-release; then
  echo "Tails OS is required. Run this from Tails after booting." >&2
  exit 2
fi
if [[ "$(id -u)" -eq 0 ]]; then
  echo "Run this as the Tails desktop user, not as root." >&2
  exit 2
fi
if [[ ! -d "$PERSISTENT_ROOT" || ! -w "$PERSISTENT_ROOT" ]]; then
  echo "Unlock Persistent Storage in the Tails Welcome Screen, then retry." >&2
  exit 2
fi

CHOICE="${1:-}"
if [[ -z "$CHOICE" ]]; then
  cat <<'EOF'

Select what to install:
  1) CipherStick — Bitcoin Core / cold-storage workflow
  2) MOIRÉ — Tor messaging (downloads a checksum-pinned Tails release)
  3) MoneroMixer — Monero / exchange workflow
  4) All three supported modules
  0) Exit
EOF
  read -r -p "Choice [1-4, 0 to exit]: " SELECTION
  case "$SELECTION" in
    1) CHOICE="cipherstick" ;;
    2) CHOICE="moire" ;;
    3) CHOICE="moneromixer" ;;
    4) CHOICE="all" ;;
    0|"") echo "Cancelled."; exit 0 ;;
    *) echo "Invalid choice." >&2; exit 2 ;;
  esac
fi

case "$CHOICE" in
  cipherstick|moire|moneromixer)
    exec "$ROOT_DIR/scripts/install-tails.sh" "$CHOICE"
    ;;
  all)
    cat <<'EOF'

This will install CipherStick, MOIRÉ, and MoneroMixer into Persistent Storage.
CipherStick and MoneroMixer may download additional software. Each upstream
installer may ask its own setup questions. Lethe is excluded because its
repository has no explicit license.
EOF
    read -r -p "Install all three? [y/N] " CONFIRM
    if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
      echo "Cancelled."
      exit 0
    fi
    failed=0
    for module in "${MODULES[@]}"; do
      printf '\n===== Installing %s =====\n' "$module"
      if ! "$ROOT_DIR/scripts/install-tails.sh" "$module" --yes; then
        printf 'Installation failed for %s; continuing with the next module.\n' "$module" >&2
        failed=1
      fi
    done
    if [[ "$failed" -ne 0 ]]; then
      echo "One or more modules failed. Review the messages above." >&2
      exit 1
    fi
    echo "All supported modules were installed."
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
