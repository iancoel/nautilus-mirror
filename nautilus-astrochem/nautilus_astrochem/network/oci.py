from __future__ import annotations

import os
from typing import TYPE_CHECKING, override

import oras.provider

from .utils import NautilusNetwork

if TYPE_CHECKING:
    from pathlib import Path


class NautilusNetworkRegistry(oras.provider.Registry):
    def __init__(
        self,
        hostname: str | None = None,
        insecure: bool = False,  # ruff: ignore[boolean-type-hint-positional-argument, boolean-default-value-positional-argument]
        tls_verify: bool | str = True,  # ruff: ignore[boolean-type-hint-positional-argument, boolean-default-value-positional-argument]
        auth_backend: str = 'token',
        package_path: str | None = None,
    ):
        super().__init__(hostname, insecure, tls_verify, auth_backend)

        self.package_path: str | None = package_path

    @override
    def get_tags(self) -> list[str]:  # pyright: ignore[reportIncompatibleMethodOverride]
        return super().get_tags(self.package_path)  # pyright: ignore[reportArgumentType]

    def pull_network(self, name: str, dest: Path) -> NautilusNetwork:
        """Pull a network from the registry into dest/<reference>."""
        network_dir = dest / name
        network_dir.mkdir(parents=True, exist_ok=True)

        self.pull(target=f'{self.hostname}/{self.package_path}:{name}', outdir=str(network_dir))

        return NautilusNetwork.from_path(name, network_dir)

    def push_network(self, network: NautilusNetwork) -> None:
        """Push a network to the registry under the given reference."""
        files = [
            network.gas_species,
            network.grain_species,
            network.gas_reactions,
            network.grain_reactions,
            network.surface_parameters,
            network.activation_energies_refs,
        ]

        self.push(
            files=files,
            target=f'{self.hostname}/{self.package_path}:{network.name}',
        )


def registry_from_env(hostname: str | None, package_path: str | None) -> NautilusNetworkRegistry:
    """Build a registry, resolving hostname from arg then NAUTILUS_ASTROCHEM_REGISTRY env var."""
    host = hostname or os.environ.get('NAUTILUS_ASTROCHEM_REGISTRY')
    package_path = package_path or os.environ.get('NAUTILUS_ASTROCHEM_PACKAGE_PATH')

    if not host:
        msg = 'Registry hostname required: pass --registry or set NAUTILUS_ASTROCHEM_REGISTRY'
        raise ValueError(msg)

    if package_path is None:
        msg = 'Package path required: pass --package-path or set NAUTILUS_ASTROCHEM_PACKAGE_PATH'
        raise ValueError(msg)

    insecure = not host.startswith('https://')
    host = host.removeprefix('https://').removeprefix('http://')

    return NautilusNetworkRegistry(hostname=host, insecure=insecure, package_path=package_path)
