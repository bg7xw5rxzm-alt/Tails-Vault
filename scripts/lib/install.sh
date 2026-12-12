#!/usr/bin/env bash

tails_vault_copy_snapshot() {
  local source="$1"
  local destination="$2"
  if [[ ! -d "$source" ]]; then
    printf 'Source snapshot does not exist: %s\n' "$source" >&2
    return 2
  fi
  if [[ -e "$destination" ]]; then
    printf 'Destination already exists: %s\n' "$destination" >&2
    return 3
  fi
  mkdir -p -- "$(dirname -- "$destination")"
  cp -a -- "$source" "$destination"
}

tails_vault_unpack_moire_bundle() {
  local archive="$1"
  local bundle="$2"
  local expected_sha256="$3"
  local release="$4"
  local release_commit="$5"
  local asset="$6"
  local unpack_root

  if [[ ! -f "$archive" ]]; then
    printf 'MOIRÉ archive does not exist: %s\n' "$archive" >&2
    return 2
  fi
  if ! printf '%s  %s\n' "$expected_sha256" "$archive" | sha256sum --check --status; then
    echo "MOIRÉ release checksum verification failed; refusing to unpack." >&2
    return 2
  fi

  unpack_root="$(dirname -- "$bundle")"
  mkdir -p -- "$unpack_root"
  python3 -m zipfile -e "$archive" "$unpack_root"
  if [[ ! -d "$bundle" ]]; then
    printf 'MOIRÉ archive did not contain the expected directory: %s\n' "$bundle" >&2
    return 2
  fi
  chmod +x "$bundle"/*.sh "$bundle"/app/moire "$bundle"/app/moire-bridge \
    "$bundle"/app/start-moire.sh "$bundle"/tor/tor
  if [[ ! -x "$bundle/start-moire.sh" || ! -x "$bundle/app/moire" ]]; then
    echo "MOIRÉ release is missing required executable files." >&2
    return 2
  fi
  cat >"$bundle/TAILS_VAULT_RELEASE.txt" <<EOF
Upstream: https://github.com/moire-project/moire
Release: $release
Source commit: $release_commit
Asset: $asset
SHA-256: $expected_sha256
EOF
}
