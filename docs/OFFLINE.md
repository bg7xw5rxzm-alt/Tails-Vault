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

On Tails, unlock Persistent Storage, connect to Tor, and run the one-line
command in the README. The menu copies the selected pinned snapshots into
Persistent Storage and asks before running upstream installation code.

CipherStick and MoneroMixer may download additional binaries or dependencies
from their upstream-defined endpoints. They therefore require working network
access when installing. MOIRÉ downloads its official Tails 7 bundle
(`v4.0-release`, built from `19f823adda77b452df1205ca231a9cf363d7b717`) and verifies SHA-256
`a72e8711268e238bc267bb6f3a7cfb3e5811ece4f681c105806f46c403a4198d` before
unpacking. The vendored source snapshot is `295a57a23a2795504ed8ef4537ce20b5cdb67b16`,
three commits ahead; it is not used to build the downloaded binary.

Lethe is link-only because its upstream repository publishes no license file.
Do not treat a vendored source snapshot as a security audit. Review upstream
documentation and verify any binaries before trusting them with sensitive data.
