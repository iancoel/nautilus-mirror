import glob
import os
import shutil
import sys
from pathlib import Path

from dataclasses import dataclass
from typing import Annotated
import tyro
from loguru import logger
from nautilus_astrochem.cli.plot import PlotAbundances, PlotMajorReactions


@dataclass
class RunRates:
    """Call `nautilus_rates`."""

    filename: Annotated[Path | None, tyro.conf.arg(aliases=["-f"])] = None
    """Optional path of the netCDF input file"""

    def run(self):
        from nautilus_astrochem.utils.utils import invoke_nautilus

        binary = "nautilus_rates_netcdf"
        cmd = [
            binary,
        ]

        if (filename := self.filename) is not None:
            cmd.append(filename.as_posix())

        invoke_nautilus(cmd)
