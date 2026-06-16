from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro

from nautilus_astrochem.utils.utils import check_output_file_exists


@dataclass
class RunRates:
    """Call `nautilus_rates`."""

    filename: Annotated[Path | None, tyro.conf.arg(aliases=['-f'])] = None
    """Optional path of the netCDF input file"""

    def run(self):
        from nautilus_astrochem.utils.utils import invoke_nautilus

        invoke_nautilus(['nautilus_rates_netcdf', check_output_file_exists(self.filename)])
