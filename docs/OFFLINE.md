# Offline use

The vendored source snapshots are intentionally copied into this repository.
This avoids contacting GitHub again when preparing or installing a Tails bundle.

## Vendored modules

- `vendor/cipherstick` - CipherStick/Bails, pinned MIT snapshot
- `vendor/moire` - MOIRE, pinned source-available snapshot
- `vendor/moneromixer` - MoneroMixer, pinned MIT snapshot

Lethe is **not** vendored because the upstream repository has no explicit
license file. Its repository remains available only as a documented reference.

## Tails integration

Use `scripts/install-tails.sh <module>` to copy a pinned snapshot into
Persistent Storage. It checks Tails and unlocked storage, then asks before
running upstream install code.

CipherStick and MoneroMixer may download additional binaries or dependencies
from their upstream-defined endpoints. They therefore require working network
access when installing. MOIRÉ source is vendored, but its Tails runtime bundle
is not: build it on Linux with Go, Flutter, Tor, and `ldd`, then copy
`dist/moire-tails` to `~/Persistent/Tails-Vault/moire/dist/moire-tails`.

Lethe is link-only because its upstream repository publishes no license file.
Do not treat a vendored source snapshot as a security audit. Review upstream
documentation and verify any binaries before trusting them with sensitive data.
