from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Annotated, Literal
import tyro
from loguru import logger
from xarray import Dataset, DataArray


@dataclass
class PlotAbundances:
    """Display in log-log the evolution of abundances for a set of species."""

    species: str | list[str]
    """List of species we want to display"""

    x: Annotated[int | list[int] | None, tyro.conf.arg(aliases=["-x"])] = None
    """Index of the desired spatial point"""

    t: Annotated[int | list[int] | None, tyro.conf.arg(aliases=["-t"])] = None
    """Index of the desired temporal point"""

    filename: Annotated[Path | None, tyro.conf.arg(aliases=["-f"])] = None
    """Optional path of the netCDF input file"""

    tmax: int | None = None
    """Index of the end of the output"""
    tmin: int | None = None
    """Index of the beginning of the output"""

    ext: str = 'png'
    """The extension for the output files"""

    col: Literal['spatial', 'species', None] = None
    """Select the faceting to use for columns"""
    row: Literal['spatial', 'species', None] = None
    """Select the faceting to use for rows"""

    xaxis: Literal['time', 'spatial'] = 'time'
    """Select the x-axis to use"""

    xscale: Literal['linear', 'log'] = 'log'
    """Select the x-axis scale to use"""
    yscale: Literal['linear', 'log'] = 'log'
    """Select the y-axis scale to use"""

    def run(self):
        import pint_xarray  # noqa
        import xarray as xr

        import matplotlib.pyplot as plt

        logger.log('XARRAY', f"import pint_xarray  # noqa")
        logger.log('XARRAY', f"import xarray as xr  # noqa")

        filename = self.filename or 'output.nc'

        ds = xr.open_dataset(filename)['abundances']  # Must be sync with next statement
        logger.log('XARRAY', f"ds = xr.open_dataset({filename!r})['abundances']")

        ds = prepare_ds(ds, self)

        ds.plot.line(
            x=self.xaxis,
            col=self.col,
            row=self.row,
            xscale=self.xscale, yscale=self.yscale,
        )  # Must be sync with next statement
        logger.log('XARRAY',
                   f"ds.plot.line(x={self.xaxis!r}, col={self.col!r}, row={self.row!r}, xscale={self.xscale!r}, yscale={self.yscale!r})")

        plt.gcf().savefig(f'abundances.{self.ext}')


def prepare_ds(ds: DataArray, config: PlotAbundances) -> DataArray:
    if ds.coords['spatial'].size == 1 and config.x is None:
        ds = ds.isel(spatial=0)  # Must be sync with next statement
        logger.log('XARRAY', "ds = ds.isel(spatial=0)")
        config.col = None if config.col == 'spatial' else config.col
    elif config.x is not None:
        if isinstance(config.x, int):
            config.col = None if config.col == 'spatial' else config.col

        ds = ds.isel(spatial=config.x)  # Must be sync with next statement
        logger.log('XARRAY', f"ds = ds.isel(spatial={config.x!r})")

    ds = ds.sel(species=config.species)  # Must be sync with next statement
    logger.log('XARRAY', f"ds = ds.sel(species={config.species!r})")

    if config.t is not None:
        ds = ds.isel(time=config.t)  # Must be sync with next statement
        logger.log('XARRAY', f"ds = ds.isel(time={config.t!r}))")

    if config.tmax is not None or config.tmin is not None:
        time = ds.time  # Must be sync with next statement
        logger.log('XARRAY', f"time = ds.time")

        if config.tmax is not None:
            ds = ds.where(time <= time.isel(config.tmax))  # Must be sync with next statement
            logger.log('XARRAY', f"ds = ds.where(time <= time.isel({config.tmax!r}))")

        if config.tmin is not None:
            ds = ds.where(time >= time.isel(config.tmax))  # Must be sync with next statement
            logger.log('XARRAY', f"ds = ds.where(time >= time.isel({config.tmin!r}))")

    ds = ds.assign_coords(time=ds.time.pint.quantify().pint.to('yr'),
                          spatial=ds.spatial.pint.quantify().pint.to('au'))

    logger.log('XARRAY',
               "ds = ds.assign_coords(time=ds.time.pint.quantify().pint.to('yr'), spatial=ds.spatial.pint.quantify().pint.to('au'))")

    return ds
