from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING, Annotated

import tyro
import xarray as xr
from loguru import logger
from nautilus_astrochem_code.binaries.utils import check_output_file_exists
from tyro.extras import SubcommandApp

if TYPE_CHECKING:
    from xarray.core.dataarray import DataArray

app_extract = SubcommandApp()


@app_extract.command
def abundances(p: NautilusExtractAbundances):
    """Extract the abundances of the species at a given timestep.
    Supported only in `0D` mode.
    """
    p.load_env()
    logger.debug(p)

    check_output_file_exists(p.filename)
    with xr.open_dataset(p.filename) as ds:
        ds.load()

    da = ds['abundances'].isel(time=p.t, drop=True)
    if p.species is not None:
        da = da.sel(species=p.species)

    if da.spatial.size != 1:
        msg = 'Only `0D` mode is supported.'
        raise ValueError(msg)

    da = da.squeeze('spatial', drop=True)

    write_abundances(da, p.output)


@dataclass
class NautilusExtractAbundances:
    t: Annotated[int, tyro.conf.arg(aliases=['-t'])] = -1
    """Index of the desired temporal point"""

    species: str | list[str] | None = None
    """Select species to export, if `None` all species are exported"""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('abundances.out')

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)


def write_abundances(da: DataArray, output: Path) -> None:
    """Write the abundances to a file in the proper fortran format.

    The DataArray must have as the only coordinate, `species`.
    """
    from fortranformat import FortranRecordWriter

    line = FortranRecordWriter('(A14,1e12.6)')

    with output.open('w', encoding='utf-8') as f:
        f.write('! Abundances in relative abundances with respect to Hydrogen\n')

        f.writelines(f'{line.write([f"{val.species.item():<11} = ", val.values])}\n' for val in da)
