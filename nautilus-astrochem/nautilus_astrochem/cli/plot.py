from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Annotated, Literal

import tyro

from nautilus_astrochem.utils.utils import check_output_file_exists


@dataclass
class PlotAbundances:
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

    ext: str = 'png'
    """Extension for the output files"""

    col: Literal['spatial', 'species', 'time'] | None = 'spatial'
    """Faceting to use for columns"""
    row: Literal['spatial', 'species', 'time'] | None = None
    """Faceting to use for rows"""
    hue: Literal['spatial', 'species'] | None = 'species'
    """Faceting to use for hues (line)"""

    xaxis: Literal['time', 'spatial'] = 'time'
    """x-axis to use"""

    xscale: Literal['linear', 'log'] = 'log'
    """x-axis scale to use"""
    yscale: Literal['linear', 'log'] = 'log'
    """y-axis scale to use"""

    grid: bool = True
    """Show the grid"""
    marker: str | None = None
    """Marker to use for the points"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=['-i'])] = False
    """Show the plot in a window"""

    def run(self):
        import matplotlib.pyplot as plt
        import pint_xarray  # noqa: F401
        import xarray as xr

        from nautilus_astrochem.utils.xarray_support import (
            convert_to_proper_units,
            enable_grid,
            enable_pint_matplotlib_support,
            select_spatial,
            select_species,
            select_time,
        )

        enable_pint_matplotlib_support()

        check_output_file_exists(self.filename)

        with xr.open_dataset(self.filename) as d:
            da = convert_to_proper_units(d['abundances']).load()

        da = select_time(da, self.t, self.tmin, self.tmax)
        da = select_spatial(da, self.x)
        da = select_species(da, self.species)

        fg = da.plot(
            x=self.xaxis,
            col=self.col,
            row=self.row,
            hue=self.hue,
            xscale=self.xscale,
            yscale=self.yscale,
            marker=self.marker,
        )

        if self.grid is True:
            enable_grid(fg)

        plt.gcf().savefig(f'abundances.{self.ext}', dpi=300)
        if self.interactive is True:
            plt.show()


@dataclass
class PlotElementalAbundances:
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

    ext: str = 'png'
    """Extension for the output files"""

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

    grid: bool = True
    """Show the grid"""
    marker: str | None = None
    """Marker to use for the points"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=['-i'])] = False
    """Show the plot in a window"""

    def run(self):
        import matplotlib.pyplot as plt
        import pint_xarray  # noqa: F401
        import xarray as xr

        from nautilus_astrochem.utils.xarray_support import (
            convert_to_proper_units,
            enable_grid,
            enable_pint_matplotlib_support,
            select_elemental_species,
            select_spatial,
            select_time,
        )

        enable_pint_matplotlib_support()

        check_output_file_exists(self.filename)

        with xr.open_dataset(self.filename) as d:
            da = convert_to_proper_units(d['elemental_abundances']).load()

        da = select_time(da, self.t, self.tmin, self.tmax)
        da = select_spatial(da, self.x)

        if self.elemental_species is not None:
            da = select_elemental_species(da, self.elemental_species)

        fg = da.plot(
            x=self.xaxis,
            col=self.col,
            row=self.row,
            hue=self.hue,
            xscale=self.xscale,
            yscale=self.yscale,
            marker=self.marker,
        )

        if self.grid is True:
            enable_grid(fg)

        plt.gcf().savefig(f'elemental-abundances.{self.ext}', dpi=300)
        if self.interactive is True:
            plt.show()


@dataclass
class PlotReactions:
    """Plot the major destructive and productive reactions for a given species."""

    species: str
    """Species to display"""

    x: Annotated[int | None, tyro.conf.arg(aliases=['-x'])] = None
    """Index of the desired spatial point"""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    n: Annotated[int, tyro.conf.arg(aliases=['-n'])] = 5
    """Number of major reactions to display"""

    percent: bool = True
    """Plot the rates as percentages"""

    ext: str = 'png'
    """Extension for the output files"""

    col: Literal['spatial', 'species'] = 'spatial'
    """Faceting to use for columns"""
    row: Literal['spatial', 'species'] = 'species'
    """Faceting to use for rows"""

    xscale: Literal['linear', 'log'] = 'log'
    """x-axis scale to use"""
    yscale: Literal['linear', 'log'] = 'linear'
    """y-axis scale to use"""

    grid: bool = True
    """Show the grid"""
    marker: str | None = None
    """Marker to use for the points"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=['-i'])] = False
    """Show the plot in a window"""

    def run(self):
        import matplotlib.pyplot as plt
        import pint_xarray  # noqa: F401
        import xarray as xr

        from nautilus_astrochem.utils.xarray_support import (
            convert_to_proper_units,
            enable_grid,
            enable_pint_matplotlib_support,
            get_species_rate,
            select_spatial,
        )

        enable_pint_matplotlib_support()

        check_output_file_exists(self.filename)

        with xr.open_datatree(self.filename) as d:
            d.load()

        if 'rates' not in d:
            msg = """Rates not found in the netCDF file.
            Run `nautilus-astrochem run-rates` before plotting major reactions.
            """
            raise ValueError(msg)

        d = select_spatial(d, self.x)
        cached_rates = {}
        global_ymax = 0
        global_ymin = float('inf')

        for _i, kind in enumerate(['production', 'destruction']):
            rates = get_species_rate(d, kind, self.species, self.n, percent=self.percent)
            rates = convert_to_proper_units(rates)
            cached_rates[kind] = rates
            global_ymax = max(global_ymax, rates.max().item())
            global_ymin = min(global_ymin, rates.min().item())

        figures = []
        for _i, kind in enumerate(['production', 'destruction']):
            rates = cached_rates[kind]

            if self.percent is True:
                rates.attrs['units'] = '%'

            if self.percent is True:
                ylim = (global_ymin / 2, global_ymax * 2) if self.yscale == 'log' else (0, 100)
            elif self.yscale == 'log':
                ylim = (global_ymin / 2, global_ymax * 2)
            else:
                ylim = (0, global_ymax * 1.1)

            fg = rates.plot(
                x='time',
                hue='reactions',
                col=self.col,
                row=self.row,
                xscale=self.xscale,
                yscale=self.yscale,
                size=5,
                aspect=1.6,
                ylim=ylim,
                marker=self.marker,
            )

            # make room for the legend and title
            fg.fig.subplots_adjust(top=0.9, right=0.65)

            if self.grid is True:
                enable_grid(fg)

            fg.fig.suptitle(
                f'Main {kind} reactions for {self.species} (sorted by decreasing maximum rate)',
                y=0.98,
                fontsize=13,
            )

            fg.fig.savefig(f'major_{kind}_{self.species}.{self.ext}', bbox_inches='tight', dpi=300)
            if self.interactive is True:
                figures.append(fg.fig)

        # After the loop, show all figures at once
        if self.interactive is True and figures:
            plt.show()

        # Close all figures after the interactive session ends
        plt.close('all')
