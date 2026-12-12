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

Run this in Tails after unlocking Persistent Storage. The script copies a
pinned source snapshot and asks before executing upstream installation code.
EOF
}

if [[ "$MODULE" == "--help" || "$MODULE" == "-h" ]]; then
  usage
  exit 0
fi

if [[ -z "$MODULE" ]]; then
  usage
  exit 2
fi

case "$MODULE" in
  cipherstick)
    SOURCE="$ROOT_DIR/vendor/cipherstick"
    DESTINATION="$PERSISTENT_ROOT/Tails-Vault/cipherstick"
    REPOSITORY="https://github.com/BenWestgate/Bails.git"
    COMMIT="f9651479171089072c760ca3886efb1d5065ee95"
    ;;
  moire)
    SOURCE="$ROOT_DIR/vendor/moire"
    DESTINATION="$PERSISTENT_ROOT/Tails-Vault/moire"
    REPOSITORY="https://github.com/moire-project/moire.git"
    COMMIT="295a57a23a2795504ed8ef4537ce20b5cdb67b16"
    ;;
  moneromixer)
    SOURCE="$ROOT_DIR/vendor/moneromixer"
    DESTINATION="$PERSISTENT_ROOT/Tails-Vault/moneromixer"
    REPOSITORY="https://github.com/FungibilityMatters/MoneroMixer.git"
    COMMIT="3b045ff85ffcc38b1c238c4d1b9ef61c187f97c0"
    ;;
  *)
    echo "Unsupported module: $MODULE" >&2
    usage
    exit 2
    ;;
esac

if [[ ! -f /etc/os-release ]] || ! grep -qiE '^(ID|NAME|TAILS_PRODUCT_NAME)=.*tails' /etc/os-release; then
  echo "Tails OS is required." >&2
  exit 2
fi

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Do not run this installer as root; run it as the Tails desktop user." >&2
  exit 2
fi

if [[ ! -d "$PERSISTENT_ROOT" || ! -w "$PERSISTENT_ROOT" ]]; then
  echo "Unlock Persistent Storage in the Tails Welcome Screen, then retry." >&2
  exit 2
fi

if [[ -e "$DESTINATION" ]]; then
  printf 'Destination already exists: %s\n' "$DESTINATION" >&2
  echo "Back it up or remove it manually before reinstalling." >&2
  exit 2
fi

printf 'Module: %s\nDestination: %s\n' "$MODULE" "$DESTINATION"
if [[ -d "$SOURCE" ]]; then
  echo "Source: included pinned snapshot"
else
  echo "Source: will clone the pinned upstream commit (Internet/Tor required)"
fi
case "$MODULE" in
  cipherstick)
    echo "The upstream installer may download Bitcoin Core and verify its signatures."
    ;;
  moire)
    echo "MOIRÉ needs a prebuilt Tails bundle or Go, Flutter, Tor, and build tools."
    ;;
  moneromixer)
    echo "The upstream installer may download Monero and Python components."
    ;;
esac
read -r -p "Continue? [y/N] " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "Cancelled."
  exit 0
fi

TEMP_DIR=""
cleanup() {
  if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
    rm -rf -- "$TEMP_DIR"
  fi
}
trap cleanup EXIT

if [[ ! -d "$SOURCE" ]]; then
  if ! command -v git >/dev/null 2>&1; then
    echo "Git is required to fetch the missing source snapshot." >&2
    exit 2
  fi
  TEMP_DIR="$(mktemp -d)"
  git clone --quiet --filter=blob:none --no-checkout "$REPOSITORY" "$TEMP_DIR/source"
  git -C "$TEMP_DIR/source" checkout --quiet "$COMMIT"
  ACTUAL_COMMIT="$(git -C "$TEMP_DIR/source" rev-parse HEAD)"
  if [[ "$ACTUAL_COMMIT" != "$COMMIT" ]]; then
    echo "Fetched commit does not match the pinned revision." >&2
    exit 2
  fi
  SOURCE="$TEMP_DIR/source"
fi

mkdir -p "$(dirname -- "$DESTINATION")"
cp -a "$SOURCE" "$DESTINATION"
echo "Source copied to Persistent Storage."

case "$MODULE" in
  cipherstick)
    read -r -p "Run the CipherStick installer now? [y/N] " CONFIRM
    if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
      cd "$DESTINATION"
      ./b
    else
      echo "Copied only. To install later, run: cd '$DESTINATION' && ./b"
    fi
    ;;
  moire)
    BUNDLE="$DESTINATION/dist/moire-tails"
    if [[ ! -x "$BUNDLE/start-moire.sh" ]]; then
      if command -v go >/dev/null 2>&1 && command -v flutter >/dev/null 2>&1 \
        && command -v tor >/dev/null 2>&1 && command -v ldd >/dev/null 2>&1; then
        read -r -p "Build the MOIRÉ Tails bundle now? [y/N] " CONFIRM
        if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
          cd "$DESTINATION"
          ./package_tails.sh
        else
          echo "Copied source only. Build with Go, Flutter, Tor, and ldd before starting."
        fi
      else
        echo "Copied source only; this is not runnable yet."
        echo "Build on a connected Linux machine with Go, Flutter, Tor, and ldd:"
        echo "  cd '$DESTINATION' && ./package_tails.sh"
      fi
    else
      echo "A packaged MOIRÉ Tails bundle is present."
    fi
    ;;
  moneromixer)
    read -r -p "Run the MoneroMixer installer now? It may download dependencies. [y/N] " CONFIRM
    if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
      cd "$DESTINATION"
      chmod 700 scripts/shell/setup.sh
      ./scripts/shell/setup.sh
    else
      echo "Copied only. To install later, run: cd '$DESTINATION' && ./scripts/shell/setup.sh"
    fi
    ;;
esac
