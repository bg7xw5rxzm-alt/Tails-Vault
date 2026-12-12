#!/usr/bin/env bash

tails_vault_root() {
  printf '%s/Tails-Vault' "${1%/}"
}

tails_vault_module_path() {
  local persistent_root="$1"
  local module="$2"
  case "$module" in
    cipherstick|moire|moneromixer) ;;
    *)
      printf 'Unknown Tails Vault module: %s\n' "$module" >&2
      return 2
      ;;
  esac
  printf '%s/%s' "$(tails_vault_root "$persistent_root")" "$module"
}
