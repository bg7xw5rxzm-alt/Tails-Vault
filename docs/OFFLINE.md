# Offline use

The vendored source snapshots are intentionally copied into this repository.
This avoids contacting GitHub again when preparing or installing a Tails bundle.

## Vendored modules

- `vendor/cipherstick` - CipherStick/Bails, pinned MIT snapshot
- `vendor/moire` - MOIRE, pinned source-available snapshot
- `vendor/moneromixer` - MoneroMixer, pinned MIT snapshot

Lethe is **not** vendored because the upstream repository has no explicit
license file. Its repository remains available only as a documented reference.

## Before use

1. Use `python3 -m tails_vault.cli doctor`.
2. Review `VENDORED_COMMIT.txt` and the upstream license in each vendor directory.
3. Verify the source in an environment you trust.
4. Use each upstream project's own installation instructions.
5. Do not treat vendoring as an independent security audit.

Tails Vault does not execute upstream installers automatically.

## Tails integration

Use `scripts/install-tails.sh <module>` to copy a pinned snapshot into
Persistent Storage. The script requires a Tails confirmation for each action.
Use `scripts/start-tails.sh <module>` after successful installation.
