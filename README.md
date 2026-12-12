# Tails Vault

Tails Vault is an independent, unified launcher and safety guide for privacy
workflows on Tails OS and other isolated Linux environments.

Three upstream source snapshots are included for offline use. Each remains
separate and pinned to a reviewed upstream commit. Lethe is not vendored until
its license is clarified.

## Included modules

| Module | Upstream | Purpose | Licensing |
| --- | --- | --- | --- |
| CipherStick | [BenWestgate/Bails](https://github.com/BenWestgate/Bails) | Bitcoin Core and cold-storage workflow | MIT; vendored |
| Lethe | [cempack/lethe](https://github.com/cempack/lethe) | Amnesic Tails session in an isolated VM | License not published in repository |
| Moire | [moire-project/moire](https://github.com/moire-project/moire) | Tor messaging with hybrid post-quantum ratchet | Source-available, non-commercial; vendored |
| MoneroMixer | [FungibilityMatters/MoneroMixer](https://github.com/FungibilityMatters/MoneroMixer) | Monero and exchange workflow on Tails/Whonix | MIT; vendored |

## Principles

- User action is explicit; Tails Vault never installs or starts a module automatically.
- Upstream code stays upstream.
- Binaries and generated secrets are never committed.
- MIT and source-available license boundaries are documented.
- The MoneroMixer module is an adapter and risk warning, not a guarantee of anonymity.
- Modules must be independently audited before high-risk use.

## Quick start

```bash
python3 -m tails_vault.cli
python3 -m tails_vault.cli list
python3 -m tails_vault.cli info cipherstick
python3 -m tails_vault.cli doctor
```

## Tails integration package

The Tails installer copies an upstream snapshot into Persistent Storage and
asks for confirmation before running that project's installer. It does not
run silently and does not use GitHub from inside Tails.

```bash
./scripts/install-tails.sh cipherstick
./scripts/install-tails.sh moire
./scripts/install-tails.sh moneromixer
./scripts/start-tails.sh cipherstick
./scripts/start-tails.sh moire
./scripts/start-tails.sh moneromixer
```

Lethe is not included in the installer until its license is clarified.

Optional installation:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install .
.venv/bin/tails-vault list
```

## Development

```bash
python3 -m unittest discover -s tests -v
```
