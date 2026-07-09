from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger


def nautilus_rates(p: NautilusRates):
    """Call `nautilus_rates`."""
    from nautilus_astrochem.utils.utils import (
        check_output_file_exists,
        check_output_file_not_locked,
        invoke_nautilus,
    )

    p.load_env()
    logger.debug(p)

    output = p.output

    logger.info(f'Using output file at: `{output}`.')

    # Need to check that the file exists, otherwise it will fail
    _ = check_output_file_exists(output)

    if not check_output_file_not_locked(output):
        msg = """Output file is locked.
    Please close the file and try again.
    (Maybe you opened it in xarray, call `.close()`)
    """
        raise BlockingIOError(msg)

    invoke_nautilus('nautilus_rates_netcdf', [output.as_posix()])


@dataclass
class NautilusRates:
    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    def load_env(self):
        """Load environment variables."""
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)
