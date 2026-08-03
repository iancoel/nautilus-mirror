from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger
from tyro.extras import SubcommandApp

from nautilus_astrochem.network import registry_from_env

app_network = SubcommandApp()


@app_network.command(name='list')
def network_list(p: Annotated[NautilusNetworkList, tyro.conf.arg(name='')]):
    """List available networks in the registry."""
    logger.debug(p)

    registry = registry_from_env(p.registry, p.package_path)
    tags = registry.get_tags()

    logger.info(f'Available networks in {registry.hostname} with package path {registry.package_path}:')
    logger.info('\n'.join(tags))


@app_network.command(name='pull')
def network_pull(p: Annotated[NautilusNetworkPull, tyro.conf.arg(name='')]):
    """Pull a network from the registry into the current directory."""
    logger.debug(p)

    reg = registry_from_env(p.registry, p.package_path)
    result = reg.pull_network(p.name, p.dest)
    logger.info(f'Pulled {reg.package_path}:{p.name} to {result.path}')


@app_network.command(name='push')
def network_push(p: Annotated[NautilusNetworkPush, tyro.conf.arg(name='')]):
    """Push a local network directory to the registry."""
    from nautilus_astrochem.network.utils import NautilusNetwork

    logger.debug(p)

    network = NautilusNetwork.from_path(p.name, p.path)

    reg = registry_from_env(p.registry, p.package_path)
    logger.info(f'Pushing {p.path} as {p.name} to {reg.hostname} with package path {reg.package_path}')
    reg.push_network(network)
    logger.info(f'Pushed {p.path} as {p.name}')


@dataclass
class NautilusNetworkList:
    registry: str | None = field(
        default=None, metadata={'help': 'Registry hostname (or set NAUTILUS_ASTROCHEM_REGISTRY)'}
    )
    package_path: str = 'nautilus-astrochem/network'


@dataclass
class NautilusNetworkPull:
    name: str
    """Network reference, e.g. Networks/kida.uva.2024"""

    dest: Path = field(default_factory=Path.cwd)
    """Destination directory; network is placed at <dest>/<network>."""

    registry: str | None = None
    """Registry hostname (or set NAUTILUS_ASTROCHEM_REGISTRY)"""
    package_path: str = 'nautilus-astrochem/network'


@dataclass
class NautilusNetworkPush:
    name: str
    """
    Name of the network. (Example: kida.uva.2024)
    """
    path: Path
    """Path of the network."""

    registry: str | None = None
    """Registry hostname (or set NAUTILUS_ASTROCHEM_REGISTRY)"""

    package_path: str = 'nautilus-astrochem/network'
