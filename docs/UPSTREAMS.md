# Upstream modules

Tails Vault vendors selected upstream repositories as independent modules.
Each vendor directory is a source snapshot at an explicit commit.

| Module | Source snapshot | Installed runtime |
| --- | --- | --- |
| CipherStick | `f9651479171089072c760ca3886efb1d5065ee95` | Runs the vendored installer |
| Lethe | `f1a5b06cba562181f4e652092c36e5d166ea3517` | Not installed |
| MOIRÉ | `295a57a23a2795504ed8ef4537ce20b5cdb67b16` | `v4.0-release`, source commit `19f823adda77b452df1205ca231a9cf363d7b717`, SHA-256 `a72e8711268e238bc267bb6f3a7cfb3e5811ece4f681c105806f46c403a4198d` |
| MoneroMixer | `3b045ff85ffcc38b1c238c4d1b9ef61c187f97c0` | Runs the vendored installer |

The MOIRÉ source snapshot is three upstream commits ahead of the installed
`v4.0-release` package. GitHub's compare API shows the intervening changes are
CI configuration, audit/security documentation, Tails documentation, and an
onion-grater simulation test; the installer does not build the binary from
that newer source. The runtime package remains the official release asset,
downloaded and checked against its pinned SHA-256.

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
