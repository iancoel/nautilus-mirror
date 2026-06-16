from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger


@dataclass
class Run:
    """Call `nautilus_code`.
    `parameters.in` will be looked up in the current directory.
    """

    network: Path | None = None
    """Optional path to a network directory"""

    abundances: Path | None = None
    """Optional path to an abundances file"""

    structure_evolution: Path | None = None
    """Optional path to a structure evolution file"""
    oneD_static: Annotated[Path | None, tyro.conf.arg(name='1D-static')] = None  # noqa: N815
    """Optional path to a 1D static file"""

    output: Path | None = None
    """Optional path of the netCDF output file"""

    def run(self):
        from nautilus_astrochem.utils.utils import invoke_nautilus

        binary = 'nautilus_code'
        cmd = [
            binary,
        ]

        if (network := self.network) is not None:
            if not network.is_dir():
                msg = f'Network directory not found: `{network}`'
                raise NotADirectoryError(msg)

            logger.info(f'Using network directory at: `{network}`.')
            cmd.append(f'--network={network}')

        if (abundances := self.abundances) is not None:
            if not abundances.is_file():
                msg = f'Abundances file not found: `{abundances}`'
                raise FileNotFoundError(msg)

            logger.info(f'Using abundances file at: `{abundances}`.')
            cmd.append(f'--abundances={abundances}')

        if (structure_evolution := self.structure_evolution) is not None:
            if not structure_evolution.is_file():
                msg = f'Structure evolution file not found: `{structure_evolution}`.'
                raise FileNotFoundError(msg)

            logger.info(f'Using structure evolution file at: `{structure_evolution}`.')
            cmd.append(f'--structure_evolution={structure_evolution}')

        if (oneD_static := self.oneD_static) is not None:  # noqa: N806
            if not oneD_static.is_file():
                msg = f'1D static file not found: `{oneD_static}`.'
                raise FileNotFoundError(msg)

            logger.info(f'Using 1D static file at: `{oneD_static}`.')
            cmd.append(f'--1D-static={oneD_static}')

        if (output := self.output) is not None:
            logger.info(f'Using output file at: `{output}`.')
            logger.warning('Will force netCDF output.')
            cmd.append(f'--output={output}')

        invoke_nautilus(cmd)
