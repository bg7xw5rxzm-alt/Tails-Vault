# Upstream modules

Tails Vault uses upstream repositories as independent modules. It does not
import, copy, or redistribute their source trees.

| Module | Pinned commit | Integration mode |
| --- | --- | --- |
| CipherStick | `f9651479171089072c760ca3886efb1d5065ee95` | Documentation and launch reference |
| Lethe | `f1a5b06cba562181f4e652092c36e5d166ea3517` | Documentation and launch reference |
| MOIRÉ | `295a57a23a2795504ed8ef4537ce200b5d1a3441` | Documentation and launch reference |
| MoneroMixer | `3b045ff85ffcc38b1c238c4d1b9ef61c187f97c0` | Documentation and launch reference |

## License decisions

- **CipherStick:** MIT.
- **Lethe:** no license file is present upstream. Link-only integration is used
  until the upstream author publishes an explicit license.
- **MOIRÉ:** source-available, non-commercial dual license. Commercial use
  requires the upstream author's written license.
- **MoneroMixer:** MIT.

Pinned commits must be reviewed and updated deliberately. Dependabot-style
automated updates should not replace a commit without a security review.
