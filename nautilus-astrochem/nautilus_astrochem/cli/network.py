from dataclasses import dataclass, field
from pathlib import Path

from loguru import logger

from nautilus_astrochem.network.oci import registry_from_env


@dataclass
class NetworkList:
    """List available networks in the registry."""

    registry: str | None = field(default=None, metadata={'help': 'Registry hostname (or set NAUTILUS_REGISTRY)'})
    package_path: str = 'nautilus-astrochem/network'

    def run(self):
        registry = registry_from_env(self.registry, self.package_path)
        tags = registry.get_tags()

        logger.info(f'Available networks in {registry.hostname} with package path {registry.package_path}:')
        logger.info('\n'.join(tags))


@dataclass
class NetworkPull:
    """Pull a network from the registry into the current directory."""

    name: str
    """Network reference, e.g. Networks/kida.uva.2024"""

    dest: Path = field(default_factory=Path.cwd)
    """Destination directory; network is placed at <dest>/<network>."""

    registry: str | None = None
    """Registry hostname (or set NAUTILUS_REGISTRY)"""
    package_path: str = 'nautilus-astrochem/network'

    def run(self):
        reg = registry_from_env(self.registry, self.package_path)
        result = reg.pull_network(self.name, self.dest)
        logger.info(f'Pulled {reg.package_path}:{self.name} to {result.path}')


@dataclass
class NetworkPush:
    """Push a local network directory to the registry."""

    name: str
    """
    Name of the network. (Example: kida.uva.2024)
    """
    path: Path
    """Path of the network."""

    registry: str | None = None
    """Registry hostname (or set NAUTILUS_REGISTRY)"""

    package_path: str = 'nautilus-astrochem/network'

    def run(self):
        from nautilus_astrochem.network.utils import NautilusNetwork

        network = NautilusNetwork.from_path(self.name, self.path)

        reg = registry_from_env(self.registry, self.package_path)
        logger.info(f'Pushing {self.path} as {self.name} to {reg.hostname} with package path {reg.package_path}')
        reg.push_network(network)
        logger.info(f'Pushed {self.path} as {self.name}')
