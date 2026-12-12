#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MODULE="${1:-}"
if (($#)); then
  shift
fi
AUTO_APPROVE=0
for argument in "$@"; do
  case "$argument" in
    --yes) AUTO_APPROVE=1 ;;
    --help|-h)
      MODULE="--help"
      ;;
    *)
      printf 'Unknown option: %s\n' "$argument" >&2
      exit 2
      ;;
  esac
done
PERSISTENT_ROOT="/live/persistence/TailsData_unlocked/Persistent"
MOIRE_RELEASE="v4.0-release"
MOIRE_ARCHIVE="moire-tails-stage4.zip"
MOIRE_SHA256="a72e8711268e238bc267bb6f3a7cfb3e5811ece4f681c105806f46c403a4198d"

usage() {
  cat <<'EOF'
Usage: ./scripts/install-tails.sh MODULE

Modules:
  cipherstick
  moire
  moneromixer

Run this in Tails after unlocking Persistent Storage. The script copies a
pinned source snapshot and asks before executing upstream installation code.
The internal --yes option is for install.sh after its all-modules confirmation.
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

confirm() {
  local prompt="$1"
  if [[ "$AUTO_APPROVE" -eq 1 ]]; then
    return 0
  fi
  read -r -p "$prompt [y/N] " CONFIRM
  [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]
}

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
    echo "MOIRÉ downloads its official Tails bundle and verifies a pinned SHA-256."
    ;;
  moneromixer)
    echo "The upstream installer may download Monero and Python components."
    ;;
esac
if ! confirm "Continue?"; then
  echo "Cancelled."
  exit 0
fi

TEMP_DIR="$(mktemp -d)"
cleanup() {
  if [[ -d "$TEMP_DIR" ]]; then
    rm -rf -- "$TEMP_DIR"
  fi
}
trap cleanup EXIT

if [[ ! -d "$SOURCE" ]]; then
  if ! command -v git >/dev/null 2>&1; then
    echo "Git is required to fetch the missing source snapshot." >&2
    exit 2
  fi
  git clone --quiet --filter=blob:none --no-checkout "$REPOSITORY" "$TEMP_DIR/source"
  git -C "$TEMP_DIR/source" checkout --quiet "$COMMIT"
  ACTUAL_COMMIT="$(git -C "$TEMP_DIR/source" rev-parse HEAD)"
  if [[ "$ACTUAL_COMMIT" != "$COMMIT" ]]; then
    echo "Fetched commit does not match the pinned revision." >&2
    exit 2
  fi
  SOURCE="$TEMP_DIR/source"
fi

MOIRE_ARCHIVE_PATH=""
if [[ "$MODULE" == "moire" ]]; then
  if ! command -v sha256sum >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1; then
    echo "sha256sum and python3 are required to verify and unpack MOIRÉ." >&2
    exit 2
  fi
  URL="https://github.com/moire-project/moire/releases/download/$MOIRE_RELEASE/$MOIRE_ARCHIVE"
  MOIRE_ARCHIVE_PATH="$TEMP_DIR/$MOIRE_ARCHIVE"
  if command -v curl >/dev/null 2>&1; then
    curl --fail --location --silent --show-error --retry 3 \
      --output "$MOIRE_ARCHIVE_PATH" "$URL"
  elif command -v wget >/dev/null 2>&1; then
    wget --quiet --tries=3 --output-document="$MOIRE_ARCHIVE_PATH" "$URL"
  else
    echo "curl or wget is required to download the official MOIRÉ Tails bundle." >&2
    exit 2
  fi
  if ! printf '%s  %s\n' "$MOIRE_SHA256" "$MOIRE_ARCHIVE_PATH" \
    | sha256sum --check --status; then
    echo "MOIRÉ release checksum verification failed; refusing to install." >&2
    exit 2
  fi
  echo "MOIRÉ official release checksum verified."
fi

mkdir -p "$(dirname -- "$DESTINATION")"
cp -a "$SOURCE" "$DESTINATION"
echo "Source copied to Persistent Storage."

case "$MODULE" in
  cipherstick)
    cd "$DESTINATION"
    ./b
    ;;
  moire)
    BUNDLE="$DESTINATION/dist/moire-tails"
    if [[ ! -x "$BUNDLE/start-moire.sh" ]]; then
      mkdir -p "$DESTINATION/dist"
      python3 -m zipfile -e "$MOIRE_ARCHIVE_PATH" "$DESTINATION/dist"
      if [[ ! -d "$BUNDLE" ]]; then
        echo "MOIRÉ archive did not contain the expected moire-tails directory." >&2
        exit 2
      fi
      chmod +x "$BUNDLE"/*.sh "$BUNDLE"/app/moire "$BUNDLE"/app/moire-bridge \
        "$BUNDLE"/app/start-moire.sh "$BUNDLE"/tor/tor
      if [[ ! -x "$BUNDLE/start-moire.sh" || ! -x "$BUNDLE/app/moire" ]]; then
        echo "MOIRÉ release is missing required executable files." >&2
        exit 2
      fi
      cat >"$BUNDLE/TAILS_VAULT_RELEASE.txt" <<EOF
Upstream: https://github.com/moire-project/moire
Release: $MOIRE_RELEASE
Source commit: 19f823adda77b452df1205ca231a9cf363d7b717
Asset: $MOIRE_ARCHIVE
SHA-256: $MOIRE_SHA256
EOF
    fi
    echo "MOIRÉ is installed. Start it with: ./scripts/start-tails.sh moire"
    ;;
  moneromixer)
    cd "$DESTINATION"
    chmod 700 scripts/shell/setup.sh
    ./scripts/shell/setup.sh
    ;;
esac
