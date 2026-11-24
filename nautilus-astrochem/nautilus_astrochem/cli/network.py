from __future__ import annotations

import shutil
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger
from tyro.extras import SubcommandApp

from nautilus_astrochem.datasets.network import NetworkVersion, default_version, fetch_network

app_network = SubcommandApp()


@app_network.command
def fetch(p: Annotated[NautilusNetworkFetch, tyro.conf.arg(name='')]):
    """Fetch a chemistry network"""
    logger.trace(p)

    logger.info(f'Fetching chemistry network `{p.network_version}`')

    # Fetch the network in cache
    network = fetch_network(p.network_version)

    # Copy the network
    if p.directory is not None:
        # Ensure directory exists
        p.directory.mkdir(parents=True, exist_ok=True)

        for file in network.files:
            shutil.copy2(file, p.directory / file.name)

        logger.success(f'Network `{p.network_version}` copied to `{p.directory}`')
    else:
        logger.success(f'Network cached in `{network.path}`')


@dataclass
class NautilusNetworkFetch:
    network_version: Annotated[NetworkVersion, tyro.conf.EnumChoicesFromValues] = default_version
    """Network version to fetch"""

    directory: Annotated[Path | None, tyro.conf.arg(aliases=['-d'])] = None
    """Directory to store the network.
    By default use the user cache.
    """
