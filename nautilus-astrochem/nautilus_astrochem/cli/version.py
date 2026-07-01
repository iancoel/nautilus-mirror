from __future__ import annotations

from dataclasses import dataclass

from loguru import logger


def nautilus_version(p: NautilusVersion):
    """Print the version of the package."""
    import importlib.metadata

    logger.debug(p)

    version = importlib.metadata.version('nautilus-astrochem')

    logger.info(f'nautilus-astrochem: {version}')


@dataclass
class NautilusVersion: ...
