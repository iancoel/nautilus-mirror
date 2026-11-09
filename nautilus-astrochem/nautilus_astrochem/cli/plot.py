from __future__ import annotations

import os
from dataclasses import dataclass
from io import StringIO
from pathlib import Path
from typing import Annotated, Literal

import tyro
from loguru import logger
from nautilus_astrochem_code.binaries.utils import check_output_file_exists
from tyro.extras import SubcommandApp

app_plot = SubcommandApp()


def save_figure(fig, filename: str | None = None, *, use_buffer: bool = False, **kwargs):  # ruff:ignore[missing-type-function-argument, missing-type-kwargs]

    if use_buffer is False and filename is None:
        msg = 'Either filename or use_buffer must be provided'
        raise ValueError(msg)

    if use_buffer is True:
        buffer = StringIO()
        fig.savefig(buffer, format='svg', **kwargs)

        # Display svg content in the terminal
        print(buffer.getvalue())  # ruff:ignore[print]
        return

    fig.savefig(f'{os.getenv("NAUTILUS_ASTROCHEM_PLOT_PREFIX") or ""}{filename}', **kwargs)


@app_plot.command
def abundances(p: Annotated[NautilusPlotAbundances, tyro.conf.arg(name='')]):
    """Plot the evolution of abundances for a set of species."""
    import matplotlib.pyplot as plt
    import xarray as xr

    from nautilus_astrochem.xarray import convert_to_proper_units

    from .utils.xarray_support import (
        enable_grid,
        enable_pint_matplotlib_support,
        select_spatial,
        select_species,
        select_time,
    )

    p.load_env()
    logger.debug(p)

    enable_pint_matplotlib_support()

    check_output_file_exists(p.filename)

    with xr.open_dataset(p.filename) as d:
        da = convert_to_proper_units(d['abundances']).load()

    da = select_time(da, p.t, p.tmin, p.tmax)
    da = select_spatial(da, p.x)
    da = select_species(da, p.species)

    with xr.set_options(display_expand_data=False):
        logger.debug(da)
    fg = da.plot(  # pyright: ignore[reportCallIssue]
        x=p.xaxis,
        col=p.col,
        row=p.row,
        hue=p.hue,
        xscale=p.xscale,
        yscale=p.yscale,
        marker=p.marker,
    )

    if p.grid is True:
        enable_grid(fg)

    save_figure(plt.gcf(), filename=f'abundances.{p.ext}', use_buffer=p.buffer, dpi=300)
    if p.interactive is True:
        plt.show()


@app_plot.command
def elemental_abundances(p: Annotated[NautilusPlotElementalAbundances, tyro.conf.arg(name='')]):
    """Plot the evolution of abundances for a set of elemental species."""
    import matplotlib.pyplot as plt
    import pint_xarray  # ruff:ignore[unused-import]  # pyright: ignore[reportUnusedImport]
    import xarray as xr

    from nautilus_astrochem.xarray import convert_to_proper_units

    from .utils.xarray_support import (
        enable_grid,
        enable_pint_matplotlib_support,
        select_elemental_species,
        select_spatial,
        select_time,
    )

    p.load_env()
    logger.debug(p)

    enable_pint_matplotlib_support()

    check_output_file_exists(p.filename)

    with xr.open_dataset(p.filename) as d:
        da = convert_to_proper_units(d['elemental_abundances']).load()

    da = select_time(da, p.t, p.tmin, p.tmax)
    da = select_spatial(da, p.x)

    if p.elemental_species is not None:
        da = select_elemental_species(da, p.elemental_species)

    with xr.set_options(display_expand_data=False):
        logger.debug(da)
    fg = da.plot(  # pyright: ignore[reportCallIssue]
        x=p.xaxis,
        col=p.col,
        row=p.row,
        hue=p.hue,
        xscale=p.xscale,
        yscale=p.yscale,
        marker=p.marker,
    )

    if p.grid is True:
        enable_grid(fg)

    save_figure(plt.gcf(), filename=f'elemental-abundances.{p.ext}', use_buffer=p.buffer, dpi=300)
    if p.interactive is True:
        plt.show()


@app_plot.command
def reactions(p: Annotated[NautilusPlotReactions, tyro.conf.arg(name='')]):
    """Plot the major destructive and productive reactions for a given species."""
    import matplotlib.pyplot as plt
    import pint_xarray  # ruff:ignore[unused-import]  # pyright: ignore[reportUnusedImport]
    import xarray as xr

    from nautilus_astrochem.xarray import convert_to_proper_units, get_species_rate

    from .utils.xarray_support import (
        enable_grid,
        enable_pint_matplotlib_support,
        select_spatial,
    )

    p.load_env()
    logger.debug(p)

    enable_pint_matplotlib_support()

    check_output_file_exists(p.filename)

    with xr.open_datatree(p.filename) as d:
        d.load()

    if 'rates' not in d:
        msg = """Rates not found in the netCDF file.
        Run `nautilus-astrochem run-rates` before plotting major reactions.
        """
        raise ValueError(msg)

    d = select_spatial(d, p.x)
    cached_rates = {}
    global_ymax = 0
    global_ymin = float('inf')

    for _i, kind in enumerate(['production', 'destruction']):
        rates = get_species_rate(
            d,
            kind,  # pyright: ignore[reportArgumentType]
            p.species,
            n=p.n,
            percent=not p.no_percent,
            no_swapping=not p.with_swapping_reactions,
        )
        rates = convert_to_proper_units(rates)
        cached_rates[kind] = rates
        global_ymax = max(global_ymax, rates.max().item())
        global_ymin = min(global_ymin, rates.min().item())

    figures = []
    for _i, kind in enumerate(['production', 'destruction']):
        rates = cached_rates[kind]

        if p.no_percent is False:
            rates.attrs['units'] = '%'

        if p.no_percent is False:
            ylim = (global_ymin / 2, global_ymax * 2) if p.yscale == 'log' else (0, 100)
        elif p.yscale == 'log':
            ylim = (global_ymin / 2, global_ymax * 2)
        else:
            ylim = (0, global_ymax * 1.1)

        with xr.set_options(display_expand_data=False):
            logger.debug(rates)
        fg = rates.plot(
            x='time',
            hue='reactions',
            col=p.col,
            row=p.row,
            xscale=p.xscale,
            yscale=p.yscale,
            size=5,
            aspect=1.6,
            ylim=ylim,
            marker=p.marker,
        )

        # make room for the legend and title
        fg.fig.subplots_adjust(top=0.9, right=0.65)

        if p.grid is True:
            enable_grid(fg)

        fg.fig.suptitle(
            f'Main {kind} reactions for {p.species} (sorted by decreasing maximum rate)',
            y=0.98,
            fontsize=13,
        )

        save_figure(
            fg.fig, filename=f'major_{kind}_{p.species}.{p.ext}', use_buffer=p.buffer, bbox_inches='tight', dpi=300
        )
        if p.interactive is True:
            figures.append(fg.fig)

    # After the loop, show all figures at once
    if p.interactive is True and figures:
        plt.show()

    # Close all figures after the interactive session ends
    plt.close('all')


@dataclass
class NautilusPlotAbundances:
    """Plot the evolution of abundances for a set of species."""

    species: str | list[str]
    """List of species to display"""

    x: Annotated[int | list[int] | None, tyro.conf.arg(aliases=['-x'])] = None
    """Index of the desired spatial point"""

    t: Annotated[int | list[int] | None, tyro.conf.arg(aliases=['-t'])] = None
    """Index of the desired temporal point"""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    tmax: int | None = None
    """Index of the end of the output"""
    tmin: int | None = None
    """Index of the beginning of the output"""

    col: Literal['spatial', 'species', 'time'] | None = 'spatial'
    """Faceting to use for columns"""
    row: Literal['spatial', 'species', 'time'] | None = None
    """Faceting to use for rows"""
    hue: Literal['spatial', 'species', 'time'] | None = 'species'
    """Faceting to use for hues (line)"""

    xaxis: Literal['time', 'spatial'] = 'time'
    """x-axis to use"""

    xscale: Literal['linear', 'log'] = 'log'
    """x-axis scale to use"""
    yscale: Literal['linear', 'log'] = 'log'
    """y-axis scale to use"""

    ext: Literal['png', 'svg'] | str = 'png'  # ruff:ignore[redundant-literal-union]
    """Extension for the output files"""

    grid: Annotated[bool, tyro.conf.FlagCreatePairsOff] = True
    """Show the grid"""
    marker: str | None = None
    """Marker to use for the points"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=['-i']), tyro.conf.FlagCreatePairsOff] = False
    """Show the plot in a window"""

    buffer: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    """Allow to output the plot using a buffer to display them on stdout."""

    def load_env(self):
        """Load environment variables."""

        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_FILENAME={filename}')
            self.filename = Path(filename)

        if (buffer := os.getenv('NAUTILUS_ASTROCHEM_BUFFER')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_BUFFER={buffer}')
            self.buffer = bool(buffer)

        if (grid := os.getenv('NAUTILUS_ASTROCHEM_GRID')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_GRID={grid}')
            self.grid = bool(grid)


@dataclass
class NautilusPlotElementalAbundances:
    """Plot the evolution of abundances for a set of elemental species."""

    elemental_species: str | list[str] | None = None
    """List of elemental species to display"""

    x: Annotated[int | list[int] | None, tyro.conf.arg(aliases=['-x'])] = None
    """Index of the desired spatial point"""

    t: Annotated[int | list[int] | None, tyro.conf.arg(aliases=['-t'])] = None
    """Index of the desired temporal point"""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    tmax: int | None = None
    """Index of the end of the output"""
    tmin: int | None = None
    """Index of the beginning of the output"""

    col: Literal['spatial', 'elemental_species', 'time'] | None = 'spatial'
    """Faceting to use for columns"""
    row: Literal['spatial', 'elemental_species', 'time'] | None = None
    """Faceting to use for rows"""
    hue: Literal['spatial', 'elemental_species'] | None = 'elemental_species'
    """Faceting to use for hues (line)"""

    xaxis: Literal['time', 'spatial'] = 'time'
    """x-axis to use"""

    xscale: Literal['linear', 'log'] = 'log'
    """x-axis scale to use"""
    yscale: Literal['linear', 'log'] = 'log'
    """y-axis scale to use"""

    ext: Literal['png', 'svg'] | str = 'png'  # ruff:ignore[redundant-literal-union]
    """Extension for the output files"""

    grid: Annotated[bool, tyro.conf.FlagCreatePairsOff] = True
    """Show the grid"""
    marker: str | None = None
    """Marker to use for the points"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=['-i']), tyro.conf.FlagCreatePairsOff] = False
    """Show the plot in a window"""

    buffer: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    """Allow to output the plot using a buffer to display them on stdout."""

    def load_env(self):
        """Load environment variables."""

        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_FILENAME={filename}')
            self.filename = Path(filename)

        if (buffer := os.getenv('NAUTILUS_ASTROCHEM_BUFFER')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_BUFFER={buffer}')
            self.buffer = bool(buffer)

        if (grid := os.getenv('NAUTILUS_ASTROCHEM_GRID')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_GRID={grid}')
            self.grid = bool(grid)


@dataclass
class NautilusPlotReactions:
    """Plot the major destructive and productive reactions for a given species."""

    species: str
    """Species to display"""

    x: Annotated[int | None, tyro.conf.arg(aliases=['-x'])] = None
    """Index of the desired spatial point"""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    n: Annotated[int, tyro.conf.arg(aliases=['-n'])] = 5
    """Number of major reactions to display"""

    no_percent: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    """Plot the rates as raw values instead of percentages"""

    with_swapping_reactions: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    """Include reaction of type 40 or 41, JX -> KX or KX -> JX"""

    col: Literal['spatial', 'species'] = 'spatial'
    """Faceting to use for columns"""
    row: Literal['spatial', 'species'] = 'species'
    """Faceting to use for rows"""

    xscale: Literal['linear', 'log'] = 'log'
    """x-axis scale to use"""
    yscale: Literal['linear', 'log'] = 'linear'
    """y-axis scale to use"""

    ext: Literal['png', 'svg'] | str = 'png'  # ruff:ignore[redundant-literal-union]
    """Extension for the output files"""

    grid: Annotated[bool, tyro.conf.FlagCreatePairsOff] = True
    """Show the grid"""
    marker: str | None = None
    """Marker to use for the points"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=['-i']), tyro.conf.FlagCreatePairsOff] = False
    """Show the plot in a window"""

    buffer: Annotated[bool, tyro.conf.FlagCreatePairsOff] = False
    """Allow to output the plot using a buffer to display them on stdout."""

    def load_env(self):
        """Load environment variables."""

        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_FILENAME={filename}')
            self.filename = Path(filename)

        if (buffer := os.getenv('NAUTILUS_ASTROCHEM_BUFFER')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_BUFFER={buffer}')
            self.buffer = bool(buffer)

        if (grid := os.getenv('NAUTILUS_ASTROCHEM_GRID')) is not None:
            logger.debug(f'Loading environment variable NAUTILUS_ASTROCHEM_GRID={grid}')
            self.grid = bool(grid)
