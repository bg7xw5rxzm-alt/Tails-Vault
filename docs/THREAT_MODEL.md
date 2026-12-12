# Threat model

## Scope

Tails Vault is a launcher and module index. It does not claim to make an unsafe
host safe, to guarantee anonymity, or to replace independent security audits.

## Protected goals

- Make upstream identity and pinned revisions visible.
- Prevent accidental automatic installation or execution.
- Keep license and redistribution restrictions visible.
- Direct high-risk operations to isolated Tails or VM workflows.

## Explicitly not protected

- Compromise of the host firmware or operating-system kernel.
- Loss of seed phrases, recovery shares or physical backups.
- Transaction-linkage, exchange-trace or blockchain-analysis risks.
- Bugs in upstream software.
- Social engineering or coerced decryption.

## Module-specific cautions

- **CipherStick:** verify recovery flows and backups before storing funds.
- **Lethe:** verify the Tails image, KVM isolation and host threat model.
- **MOIRÉ:** the upstream project describes itself as not independently audited.
- **MoneroMixer:** privacy tools do not guarantee anonymity or compliance.
