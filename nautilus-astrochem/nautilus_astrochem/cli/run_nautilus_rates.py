from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro


@dataclass
class RunRates:
    """Call `nautilus_rates`."""

    filename: Annotated[Path | None, tyro.conf.arg(aliases=['-f'])] = None
    """Optional path of the netCDF input file"""

    def run(self):
        from nautilus_astrochem.utils.utils import invoke_nautilus

        binary = 'nautilus_rates_netcdf'
        cmd = [
            binary,
        ]

        if (filename := self.filename) is not None:
            cmd.append(filename.as_posix())

        invoke_nautilus(cmd)
