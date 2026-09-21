from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger


def nautilus_rates(p: Annotated[NautilusRates, tyro.conf.arg(name='')]):
    """Call `nautilus_rates`."""
    from .binary import invoke_binary
    from .utils import check_output_file_exists, check_output_file_not_locked

    p.load_env()
    logger.debug(p)

    match p.ascii:
        case True:
            invoke_binary(
                'nautilus_rates',
                p.as_cmd_list(),
                dry=p.dry,
                use_subprocess=p.subprocess,
                allow_sideload=p._allow_sideload,  # ruff: ignore[private-member-access]  # pyright: ignore[reportPrivateUsage]
            )
        case False:
            check_output_file_exists(p.output)
            # check that there is no lock on the output file
            check_output_file_not_locked(p.output)

            logger.info(f'Using output file at: `{p.output}`.')

            invoke_binary(
                'nautilus_rates_netcdf',
                p.as_cmd_list(),
                dry=p.dry,
                use_subprocess=p.subprocess,
                allow_sideload=p._allow_sideload,  # ruff: ignore[private-member-access]  # pyright: ignore[reportPrivateUsage]
            )


OutputMode = tyro.conf.create_mutex_group(required=False, title='output mode')


@dataclass
class NautilusRates:
    output: Annotated[Path, OutputMode, tyro.conf.arg(aliases=['-o'])] = Path('output.nc')
    """Path of the netCDF file, used as input and output (ignored in ascii mode)  [env: NAUTILUS_ASTROCHEM_OUTPUT]"""

    ascii: Annotated[bool, OutputMode, tyro.conf.FlagCreatePairsOff] = False
    """Force the output to use ASCII [env: NAUTILUS_ASTROCHEM_ASCII]"""

    dry: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    subprocess: tyro.conf.Suppress[bool] = True
    _allow_sideload: tyro.conf.Suppress[bool] = False
    """Internal attributes to allow sideloading the binary."""

    def call(self):
        nautilus_rates(self)

    def load_env(self):
        """Load environment variables."""
        import os

        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)

        if (ascii := os.getenv('NAUTILUS_ASTROCHEM_ASCII')) is not None:  # ruff: ignore[builtin-variable-shadowing]
            self.ascii = bool(ascii)

        if (dry := os.getenv('NAUTILUS_ASTROCHEM_DRY')) is not None:
            self.dry = bool(dry)

    def as_cmd_list(self) -> list[str]:
        args = (f'{self.output.as_posix()}' if self.ascii is False else None,)
        return list(filter(None, args))
