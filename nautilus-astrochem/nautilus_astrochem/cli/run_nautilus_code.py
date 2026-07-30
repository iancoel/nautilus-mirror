from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger


def nautilus_code(p: NautilusCode):
    """Call `nautilus_code`."""
    from nautilus_astrochem.utils.utils import check_output_file_not_locked, invoke_nautilus

    p.load_env()
    logger.debug(p)
    cmd = []

    if not (abundances := p.abundances).is_file():
        msg = f'Abundances file not found: `{abundances}`'
        raise FileNotFoundError(msg)

    if not (parameters := p.parameters).is_file():
        msg = f'Parameters file not found: `{parameters}`'
        raise FileNotFoundError(msg)

    if not (network := p.network).is_dir():
        msg = f'Network directory not found: `{network}`'
        raise NotADirectoryError(msg)

    if not check_output_file_not_locked(output := p.output):
        msg_0 = """Output file is locked.
    Please close the file and try again.
    (Maybe you opened it in xarray, call `.close()`)
    """
        raise BlockingIOError(msg_0)

    logger.info(f'Using abundances file at: `{abundances}`.')
    logger.info(f'Using parameters file at: `{parameters}`.')
    logger.info(f'Using network directory at: `{network}`.')
    logger.info(f'Using output file at: `{output}`.')

    cmd.extend((
        f'--abundances={abundances}',
        f'--parameters={parameters}',
        f'--network={network}',
        f'--output={output}',
    ))

    if (structure_evolution := p.structure_evolution) is not None:
        if not structure_evolution.is_file():
            msg = f'Structure evolution file not found: `{structure_evolution}`.'
            raise FileNotFoundError(msg)

        logger.info(f'Using structure evolution file at: `{structure_evolution}`.')
        cmd.append(f'--structure_evolution={structure_evolution}')

    if (oneD_static := p.oneD_static) is not None:  # ruff: ignore[non-lowercase-variable-in-function]
        if not oneD_static.is_file():
            msg = f'1D static file not found: `{oneD_static}`.'
            raise FileNotFoundError(msg)

        logger.info(f'Using 1D static file at: `{oneD_static}`.')
        cmd.append(f'--1D-static={oneD_static}')

    invoke_nautilus('nautilus_code', cmd)


@dataclass
class NautilusCode:
    abundances: Path = Path('abundances.in')
    """Path to an abundances file"""
    parameters: Path = Path('parameters.in')
    """Path to a parameters file"""

    network: Path = Path()
    """Optional path to a network directory"""

    structure_evolution: Path | None = None
    """Optional path to a structure evolution file"""
    oneD_static: Annotated[Path | None, tyro.conf.arg(name='1D-static')] = None  # ruff: ignore[mixed-case-variable-in-class-scope]
    """Optional path to a 1D static file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('output.nc')
    """Path of the netCDF output file"""

    def load_env(self):
        """Load environment variables."""
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)
