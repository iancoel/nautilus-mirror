from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger
from tyro.extras import SubcommandApp

app_export = SubcommandApp()


@app_export.command
def ascii(p: Annotated[NautilusExportAscii, tyro.conf.arg(name='')]) -> None:  # ruff: ignore[builtin-variable-shadowing]
    """Export the netcdf file content to the old ascii format."""

    p.load_env()
    logger.debug(p)


@dataclass
class NautilusExportAscii:
    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)
