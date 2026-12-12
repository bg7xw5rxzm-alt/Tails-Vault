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

Clone the integration package once on a network-connected machine or in Tails
with Tor available. The included source snapshots mean you do not need to
clone the three upstream repositories separately:

```bash
git clone https://github.com/bg7xw5rxzm-alt/Tails-Vault.git
cd Tails-Vault
./scripts/install-tails.sh cipherstick
./scripts/install-tails.sh moire
./scripts/install-tails.sh moneromixer
./scripts/start-tails.sh cipherstick
./scripts/start-tails.sh moneromixer
```

The installer checks for Tails and unlocked Persistent Storage, copies the
module, and asks before running upstream install code. CipherStick and
MoneroMixer can still download their own dependencies and software, so their
first install needs working network access through Tails.

MOIRÉ needs a built Tails bundle. Build it on a Linux machine with Go, Flutter,
Tor, and `ldd`, then copy the generated `dist/moire-tails` directory to
`~/Persistent/Tails-Vault/moire/dist/moire-tails` in Tails. Then run:

```bash
./scripts/start-tails.sh moire
```

MOIRÉ will use Tails' system Tor and may ask for the administration password
to configure its onion-grater permission for the current Tails session.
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
