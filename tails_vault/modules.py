"""Pinned upstream source and runtime module definitions."""

from dataclasses import asdict, dataclass
from typing import Any


@dataclass(frozen=True)
class Module:
    id: str
    name: str
    repository: str
    commit: str
    purpose: str
    license: str
    risk: str
    requirements: tuple[str, ...]
    release: str | None = None
    release_commit: str | None = None
    release_sha256: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)


MODULES: tuple[Module, ...] = (
    Module(
        id="cipherstick",
        name="CipherStick (formerly Bails)",
        repository="https://github.com/BenWestgate/Bails",
        commit="f9651479171089072c760ca3886efb1d5065ee95",
        purpose="Bitcoin Core, offline signing, cold-storage and backup workflow.",
        license="MIT",
        risk="High: protect seed phrases and signing devices; test recovery before use.",
        requirements=("Tails OS", "Persistent Storage", "Git"),
    ),
    Module(
        id="lethe",
        name="Lethe",
        repository="https://github.com/cempack/lethe",
        commit="f1a5b06cba562181f4e652092c36e5d166ea3517",
        purpose="Run Tails inside an amnesic KVM-backed VM session.",
        license="No license file published by the upstream repository",
        risk="High: not for redistribution or commercial use without upstream clarification.",
        requirements=("Linux host", "QEMU/KVM", "Bubblewrap"),
    ),
    Module(
        id="moire",
        name="MOIRE",
        repository="https://github.com/moire-project/moire",
        commit="295a57a23a2795504ed8ef4537ce20b5cdb67b16",
        purpose="Tor onion messaging with a post-quantum hybrid ratchet.",
        license="MOIRE Source-Available Dual License 1.0",
        risk="High: upstream is not independently audited; non-commercial use only.",
        requirements=("Tails OS 7", "Tor", "Internet for the pinned release download"),
        release="v4.0-release",
        release_commit="19f823adda77b452df1205ca231a9cf363d7b717",
        release_sha256="a72e8711268e238bc267bb6f3a7cfb3e5811ece4f681c105806f46c403a4198d",
    ),
    Module(
        id="moneromixer",
        name="MoneroMixer",
        repository="https://github.com/FungibilityMatters/MoneroMixer",
        commit="3b045ff85ffcc38b1c238c4d1b9ef61c187f97c0",
        purpose="Monero wallet and external exchange workflow for Tails or Whonix.",
        license="MIT",
        risk="High: exchange and timing risks remain; privacy is not guaranteed.",
        requirements=("Tails OS or Whonix", "Tor", "Monero wallet CLI"),
    ),
)


def get_module(module_id: str) -> Module | None:
    return next((module for module in MODULES if module.id == module_id), None)
