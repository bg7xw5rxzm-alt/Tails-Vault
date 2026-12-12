# Tails Vault

Tails Vault is an independent, unified launcher and safety guide for privacy
workflows on Tails OS and other isolated Linux environments.

It does **not** copy or merge upstream source code. Each tool remains a separate
project and is pinned to a reviewed upstream commit.

## Included modules

| Module | Upstream | Purpose | Licensing |
| --- | --- | --- | --- |
| CipherStick | [BenWestgate/Bails](https://github.com/BenWestgate/Bails) | Bitcoin Core and cold-storage workflow | MIT |
| Lethe | [cempack/lethe](https://github.com/cempack/lethe) | Amnesic Tails session in an isolated VM | License not published in repository |
| Moire | [moire-project/moire](https://github.com/moire-project/moire) | Tor messaging with hybrid post-quantum ratchet | Source-available, non-commercial |
| MoneroMixer | [FungibilityMatters/MoneroMixer](https://github.com/FungibilityMatters/MoneroMixer) | Monero and exchange workflow on Tails/Whonix | MIT |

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
