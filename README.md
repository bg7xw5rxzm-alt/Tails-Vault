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

- User action is explicit; installers ask before running upstream code.
- Vendored upstream snapshots remain unmodified and clearly attributed.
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

On Tails, unlock Persistent Storage, connect to Tor, open a Terminal, and paste
this one-line installer. It clones Tails Vault and opens an install menu:

```bash
git clone --depth 1 https://github.com/bg7xw5rxzm-alt/Tails-Vault.git "$HOME/Tails-Vault" && "$HOME/Tails-Vault/install.sh"
```

The command opens a menu; choose a module or install all three. To skip the
menu and start the all-modules flow directly, append `all`:

```bash
git clone --depth 1 https://github.com/bg7xw5rxzm-alt/Tails-Vault.git "$HOME/Tails-Vault" && "$HOME/Tails-Vault/install.sh" all
```

The installer checks Tails and unlocked
Persistent Storage, copies sources, and asks before running upstream install
code. If the repository is private, GitHub authentication is required to clone
it. CipherStick and MoneroMixer may download their own dependencies and
software, so their first install needs working network access through Tails.

MOIRÉ downloads the official Tails release and verifies it against a pinned
SHA-256 before unpacking. Starting it may require the Tails administration
password to grant its onion-grater permission for the current session.

```bash
cd "$HOME/Tails-Vault"
./scripts/start-tails.sh moire
```

Lethe is not included because its upstream repository has no license granting
redistribution or modification rights.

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
