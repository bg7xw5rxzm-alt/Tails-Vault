#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MODULE="${1:-}"
PERSISTENT_ROOT="/live/persistence/TailsData_unlocked/Persistent"

usage() {
  cat <<'EOF'
Usage: ./scripts/install-tails.sh MODULE

Modules:
  cipherstick
  moire
  moneromixer

The installer requires Tails and asks before copying or running upstream code.
EOF
}

if [[ -z "$MODULE" ]]; then
  usage
  exit 2
fi

if [[ ! -f /etc/os-release ]] || ! grep -q 'NAME="Tails"' /etc/os-release; then
  echo "Tails OS is required." >&2
  exit 2
fi

case "$MODULE" in
  cipherstick)
    SOURCE="$ROOT_DIR/vendor/cipherstick"
    DESTINATION="$PERSISTENT_ROOT/Tails-Vault/cipherstick"
    ;;
  moire)
    SOURCE="$ROOT_DIR/vendor/moire"
    DESTINATION="$PERSISTENT_ROOT/Tails-Vault/moire"
    ;;
  moneromixer)
    SOURCE="$ROOT_DIR/vendor/moneromixer"
    DESTINATION="$PERSISTENT_ROOT/Tails-Vault/moneromixer"
    ;;
  *)
    echo "Unsupported module: $MODULE" >&2
    usage
    exit 2
    ;;
esac

if [[ ! -d "$PERSISTENT_ROOT" ]]; then
  echo "Tails Persistent Storage is not unlocked or mounted." >&2
  exit 2
fi

printf 'Tails Vault will copy %s to:\n  %s\n' "$MODULE" "$DESTINATION"
read -r -p "Continue? [y/N] " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "Cancelled."
  exit 0
fi

mkdir -p "$(dirname -- "$DESTINATION")"
if [[ -e "$DESTINATION" ]]; then
  printf 'Destination already exists: %s\n' "$DESTINATION" >&2
  echo "Remove or back up it manually before installing." >&2
  exit 2
fi

cp -a "$SOURCE" "$DESTINATION"
echo "Copied $MODULE to Persistent Storage."

case "$MODULE" in
  cipherstick)
    printf 'Run the CipherStick installer now? This may download Bitcoin software.\n'
    read -r -p "Continue? [y/N] " CONFIRM
    if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
      cd "$DESTINATION"
      ./b
    fi
    ;;
  moire)
    echo "MOIRÉ requires Go and Flutter to build from source."
    echo "Run this only if the required build tools are already installed:"
    echo "  cd $DESTINATION && ./package_tails.sh"
    echo "Use $DESTINATION/package_tails.sh/start-moire.sh after packaging."
    ;;
  moneromixer)
    printf 'Run the MoneroMixer installer now? It may download software and dependencies.\n'
    read -r -p "Continue? [y/N] " CONFIRM
    if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
      cd "$DESTINATION"
      chmod 700 scripts/shell/setup.sh
      ./scripts/shell/setup.sh
    fi
    ;;
esac
