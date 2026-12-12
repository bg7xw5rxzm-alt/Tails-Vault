#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT_DIR/scripts/lib/paths.sh"
source "$ROOT_DIR/scripts/lib/install.sh"

grep -Fq 'source "$ROOT_DIR/scripts/lib/paths.sh"' "$ROOT_DIR/install.sh"
grep -Fq 'source "$ROOT_DIR/scripts/lib/paths.sh"' "$ROOT_DIR/scripts/install-tails.sh"
grep -Fq 'source "$SCRIPT_DIR/lib/paths.sh"' "$ROOT_DIR/scripts/start-tails.sh"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf -- "$WORK_DIR"' EXIT

PERSISTENT_ROOT="$WORK_DIR/Persistent"
for module in cipherstick moire moneromixer; do
  expected="$PERSISTENT_ROOT/Tails-Vault/$module"
  actual="$(tails_vault_module_path "$PERSISTENT_ROOT" "$module")"
  [[ "$actual" == "$expected" ]]
done

SOURCE="$WORK_DIR/source"
DESTINATION="$(tails_vault_module_path "$PERSISTENT_ROOT" cipherstick)"
mkdir -p "$SOURCE"
printf 'snapshot\n' >"$SOURCE/file.txt"
tails_vault_copy_snapshot "$SOURCE" "$DESTINATION"
[[ "$(cat "$DESTINATION/file.txt")" == "snapshot" ]]
if tails_vault_copy_snapshot "$SOURCE" "$DESTINATION" 2>/dev/null; then
  echo "copy helper overwrote an existing destination" >&2
  exit 1
fi

ARCHIVE="$WORK_DIR/moire.zip"
python3 - "$ARCHIVE" <<'PY'
import sys
import zipfile

files = (
    "moire-tails/start-moire.sh",
    "moire-tails/app/moire",
    "moire-tails/app/moire-bridge",
    "moire-tails/app/start-moire.sh",
    "moire-tails/tor/tor",
)
with zipfile.ZipFile(sys.argv[1], "w") as archive:
    for path in files:
        archive.writestr(path, "#!/bin/sh\nexit 0\n")
PY

BUNDLE="$PERSISTENT_ROOT/Tails-Vault/moire/dist/moire-tails"
SHA256="$(sha256sum "$ARCHIVE" | cut -d' ' -f1)"
tails_vault_unpack_moire_bundle "$ARCHIVE" "$BUNDLE" "$SHA256" \
  "test-release" "0123456789abcdef0123456789abcdef01234567" "moire.zip"
[[ -x "$BUNDLE/start-moire.sh" ]]
[[ -x "$BUNDLE/app/moire" ]]
grep -q 'Release: test-release' "$BUNDLE/TAILS_VAULT_RELEASE.txt"

TAMPERED="$WORK_DIR/tampered.zip"
cp "$ARCHIVE" "$TAMPERED"
printf x >>"$TAMPERED"
TAMPERED_BUNDLE="$PERSISTENT_ROOT/Tails-Vault/moire/tampered/moire-tails"
if tails_vault_unpack_moire_bundle "$TAMPERED" "$TAMPERED_BUNDLE" "$SHA256" \
  "test-release" "0123456789abcdef0123456789abcdef01234567" "moire.zip" 2>/dev/null; then
  echo "MOIRÉ helper accepted a mismatched checksum" >&2
  exit 1
fi
[[ ! -e "$TAMPERED_BUNDLE" ]]
