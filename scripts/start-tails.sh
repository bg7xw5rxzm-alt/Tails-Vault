#!/usr/bin/env bash
set -euo pipefail

MODULE="${1:-}"
PERSISTENT_ROOT="/live/persistence/TailsData_unlocked/Persistent/Tails-Vault"

usage() {
  echo "Usage: ./scripts/start-tails.sh MODULE"
  echo "Modules: cipherstick, moire, moneromixer"
}

if [[ -z "$MODULE" ]]; then
  usage
  exit 2
fi

case "$MODULE" in
  cipherstick)
    TARGET="$PERSISTENT_ROOT/cipherstick"
    if [[ -x "$TARGET/b" ]]; then
      cd "$TARGET"
      ./b
    else
      echo "CipherStick is not installed in Persistent Storage." >&2
      exit 2
    fi
    ;;
  moire)
    TARGET="$PERSISTENT_ROOT/moire/dist/moire-tails"
    if [[ -x "$TARGET/start-moire.sh" ]]; then
      cd "$TARGET"
      ./start-moire.sh
    else
      echo "MOIRÉ is not packaged. Build it first with vendor/moire/package_tails.sh." >&2
      exit 2
    fi
    ;;
  moneromixer)
    TARGET="$PERSISTENT_ROOT/moneromixer"
    if [[ -x "$TARGET/start" ]]; then
      cd "$TARGET"
      ./start
    else
      echo "MoneroMixer is not installed in Persistent Storage." >&2
      exit 2
    fi
    ;;
  *)
    echo "Unsupported module: $MODULE" >&2
    usage
    exit 2
    ;;
esac
