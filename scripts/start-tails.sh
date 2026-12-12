#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/paths.sh"
MODULE="${1:-}"
if (($#)); then
  shift
fi
PERSISTENT_ROOT="/live/persistence/TailsData_unlocked/Persistent"

usage() {
  echo "Usage: ./scripts/start-tails.sh MODULE"
  echo "Modules: cipherstick, moire, moneromixer"
}

if [[ "$MODULE" == "--help" || "$MODULE" == "-h" ]]; then
  usage
  exit 0
fi

if [[ -z "$MODULE" ]]; then
  usage
  exit 2
fi

if [[ ! -f /etc/os-release ]] || ! grep -qiE '^(ID|NAME|TAILS_PRODUCT_NAME)=.*tails' /etc/os-release; then
  echo "Tails OS is required." >&2
  exit 2
fi

case "$MODULE" in
  cipherstick)
    if command -v gtk-launch >/dev/null 2>&1; then
      exec gtk-launch bitcoin-qt
    fi
    echo "CipherStick is installed; launch 'Bitcoin Core' from Applications > Office." >&2
    exit 2
    ;;
  moire)
    MODULE_ROOT="$(tails_vault_module_path "$PERSISTENT_ROOT" moire)"
    TARGET="$MODULE_ROOT/dist/moire-tails"
    if [[ -x "$TARGET/start-moire.sh" ]]; then
      cd "$TARGET"
      exec ./start-moire.sh "$@"
    fi
    echo "MOIRÉ is not installed. Run ./install.sh moire from the Tails Vault checkout." >&2
    exit 2
    ;;
  moneromixer)
    TARGET="$(tails_vault_module_path "$PERSISTENT_ROOT" moneromixer)"
    if [[ -x "$TARGET/start" ]]; then
      cd "$TARGET"
      exec ./start
    fi
    echo "MoneroMixer is not installed. Run ./scripts/install-tails.sh moneromixer first." >&2
    exit 2
    ;;
  *)
    echo "Unsupported module: $MODULE" >&2
    usage
    exit 2
    ;;
esac
