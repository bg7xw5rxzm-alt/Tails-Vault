# Upstream modules

Tails Vault vendors selected upstream repositories as independent modules.
Each vendor directory is a source snapshot at an explicit commit.

| Module | Pinned commit | Integration mode |
| --- | --- | --- |
| CipherStick | `f9651479171089072c760ca3886efb1d5065ee95` | Vendored source snapshot |
| Lethe | `f1a5b06cba562181f4e652092c36e5d166ea3517` | Documentation and launch reference |
| MOIRÉ | `295a57a23a2795504ed8ef4537ce20b5cdb67b16` | Vendored source snapshot |
| MoneroMixer | `3b045ff85ffcc38b1c238c4d1b9ef61c187f97c0` | Vendored source snapshot |

## License decisions

- **CipherStick:** MIT.
- **Lethe:** no license file is present upstream. Link-only integration is used
  until the upstream author publishes an explicit license. It is not cloned,
  copied, or launched by Tails Vault.
- **MOIRÉ:** source-available, non-commercial dual license. Commercial use
  requires the upstream author's written license.
- **MoneroMixer:** MIT.

Pinned commits must be reviewed and updated deliberately. Dependabot-style
automated updates should not replace a commit without a security review.
