from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger


@dataclass
class RunRates:
    """Call `nautilus_rates`."""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    def run(self):
        from nautilus_astrochem.utils.utils import (
            check_output_file_exists,
            check_output_file_not_locked,
            invoke_nautilus,
        )

        logger.info(f'Using output file at: `{self.output}`.')

        # Need to check that the file exists, otherwise it will fail
        _ = check_output_file_exists(self.output)

        if not check_output_file_not_locked(self.output):
            msg = """Output file is locked.
Please close the file and try again.
(Maybe you opened it in xarray, call `.close()`)
"""
            raise BlockingIOError(msg)

        invoke_nautilus(['nautilus_rates_netcdf', self.output])
