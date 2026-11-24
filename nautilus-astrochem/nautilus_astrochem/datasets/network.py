from concurrent.futures import ThreadPoolExecutor
from functools import partial
from pathlib import Path
from typing import Final, Literal

import pooch

from nautilus_astrochem.network import NautilusNetwork

type NetworkVersion = Literal['kida.uva.2024', 'kida.uva.2024_89']
"""Supported network versions"""

default_version: Final[NetworkVersion] = 'kida.uva.2024'


def fetch_network(network_version: NetworkVersion) -> NautilusNetwork:
    """Allows to fetch the network from the repository."""

    from importlib import metadata, resources

    # Create pooch from the online repo.
    p = pooch.create(
        path=pooch.os_cache('nautilus-astrochem'),
        base_url='https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus/raw/{version}/Networks/',
        version=metadata.version('nautilus-astrochem'),
        version_dev='main',
        registry=None,
    )

    # Load the registry from the embed registry file.
    with resources.open_text('nautilus_astrochem', 'network', '../datasets/registry.txt', encoding='utf-8') as f:
        p.load_registry(f)  # pyright: ignore[reportArgumentType]

    downloader = pooch.HTTPDownloader(headers={'User-Agent': 'NautilusAstrochem'})

    # Fetch files from the network
    with ThreadPoolExecutor(max_workers=10) as executor:
        paths = executor.map(
            partial(p.fetch, downloader=downloader),  # pyright: ignore[reportArgumentType]
            (f.as_posix() for f in NautilusNetwork(name='cache', path=Path(network_version)).files),
        )

    # Create the network
    network_path = Path(next(paths)).parent
    network = NautilusNetwork(name=network_version, path=network_path)

    if not network.exists:
        msg = 'One of the network files does not exist.'
        raise FileNotFoundError(msg)

    return network
