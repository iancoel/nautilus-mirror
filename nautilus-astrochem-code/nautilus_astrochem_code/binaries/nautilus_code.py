from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro


def nautilus_code(
    p: Annotated[NautilusCode, tyro.conf.arg(name='')],
) -> None:
    """Call `nautilus_code`."""
    from loguru import logger

    from .binary import invoke_binary
    from .utils import check_network_present, check_output_file_not_locked

    p.load_env()
    logger.debug(p)

    if not (parameters := p.parameters).is_file():
        msg = f'Parameters file not found: `{parameters}`'
        raise FileNotFoundError(msg)

    if not (abundances := p.abundances).is_file():
        msg = f'Abundances file not found: `{abundances}`'
        raise FileNotFoundError(msg)

    # Ensure directory exists and files present.
    check_network_present(p.network)

    logger.info(f'Using abundances file at: `{abundances}`.')
    logger.info(f'Using parameters file at: `{parameters}`.')
    logger.info(f'Using network directory at: `{p.network}`.')

    if (structure_evolution := p.structure_evolution) is not None:
        if not structure_evolution.is_file():
            msg = f'Structure evolution file not found: `{structure_evolution}`.'
            raise FileNotFoundError(msg)

        logger.info(f'Using structure evolution file at: `{structure_evolution}`.')

    if p.ascii is False:
        # check that there is no lock on the output file
        check_output_file_not_locked(p.output)

        logger.info(f'Using output file at: `{p.output}`.')

    invoke_binary(
        'nautilus_code',
        p.as_cmd_list(),
        dry=p.dry,
        use_subprocess=p.subprocess,
        allow_sideload=p._allow_sideload,  # pyright: ignore[reportPrivateUsage]  # ruff: ignore[private-member-access]
    )


OutputMode = tyro.conf.create_mutex_group(required=False, title='output mode')
SpatialMode = tyro.conf.create_mutex_group(required=False, title='`0D+T` or `1D`')


@dataclass
class NautilusCode:
    """Invoke `nautilus_code`."""

    abundances: Path = Path('abundances.in')
    """Path to an abundances file"""
    parameters: Path = Path('parameters.in')
    """Path to a parameters file"""

    network: Path = Path('network')
    """Optional path to a network directory"""

    structure_evolution: Annotated[Path | None, SpatialMode, tyro.conf.DisallowNone] = None
    """Optional path to a structure evolution file"""
    oneD_static: Annotated[Path | None, SpatialMode, tyro.conf.arg(name='1D-static'), tyro.conf.DisallowNone] = None  # ruff: ignore[mixed-case-variable-in-class-scope]
    """Optional path to a 1D static file"""

    output: Annotated[Path, OutputMode, tyro.conf.arg(aliases=['-o'])] = Path('output.nc')
    """Path of the netCDF output file (ignored in ascii mode)  [env: NAUTILUS_ASTROCHEM_OUTPUT]"""

    ascii: Annotated[bool, OutputMode, tyro.conf.FlagCreatePairsOff] = False
    """Force the output to use ASCII [env: NAUTILUS_ASTROCHEM_ASCII]"""

    silent: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    """Allow to silence progression messages"""

    _no_solver_for_test: tyro.conf.Suppress[bool] = False
    """TEST: Allow skipping the solver step to test file creation"""

    dry: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    subprocess: tyro.conf.Suppress[bool] = True
    _allow_sideload: tyro.conf.Suppress[bool] = False
    """Internal attributes to allow sideloading the binary."""

    def call(self):
        nautilus_code(self)

    def load_env(self):
        """Load environment variables."""
        import os

        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)

        if (ascii := os.getenv('NAUTILUS_ASTROCHEM_ASCII')) is not None:  # ruff: ignore[builtin-variable-shadowing]
            self.ascii = bool(ascii)

        if (silent := os.getenv('NAUTILUS_ASTROCHEM_SILENT')) is not None:
            self.silent = bool(silent)

        if (dry := os.getenv('NAUTILUS_ASTROCHEM_DRY')) is not None:
            self.dry = bool(dry)

        if (no_solver_for_test := os.getenv('NAUTILUS_ASTROCHEM_NO_SOLVER_FOR_TEST')) is not None:
            self._no_solver_for_test = bool(no_solver_for_test)

    def as_cmd_list(self) -> list[str]:
        args = (
            f'--parameters={self.parameters}',
            f'--abundances={self.abundances}',
            f'--network={self.network}',
            f'--structure-evolution={struct_evol}' if (struct_evol := self.structure_evolution) else None,
            f'--1D-static={one_d_static} ' if (one_d_static := self.oneD_static) else None,
            f'--output={self.output}' if self.ascii is False else None,
            '--silent' if self.silent else None,
            '--no-solver-for-test' if self._no_solver_for_test else None,
        )
        return list(filter(None, args))
