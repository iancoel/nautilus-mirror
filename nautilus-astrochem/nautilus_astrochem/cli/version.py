from __future__ import annotations

from dataclasses import dataclass
from typing import Annotated

import tyro
from loguru import logger


def nautilus_version(p: Annotated[NautilusVersion, tyro.conf.arg(name='')]):
    """Print the version of the package."""
    import importlib.metadata

    logger.trace(p)

    version = importlib.metadata.version('nautilus-astrochem')

    logger.info(f'nautilus-astrochem: {version}')


@dataclass
class NautilusVersion: ...
