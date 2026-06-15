from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Annotated, Literal

import tyro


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

    ext: str = "png"
    """The extension for the output files"""

    col: Literal["spatial", "species", "time", None] = "spatial"
    """Select the faceting to use for columns"""
    row: Literal["spatial", "species", "time", None] = None
    """Select the faceting to use for rows"""
    hue: Literal["spatial", "species", None] = "species"
    """Select the faceting to use for hues (line)"""

    xaxis: Literal["time", "spatial"] = "time"
    """Select the x-axis to use"""

    xscale: Literal["linear", "log"] = "log"
    """Select the x-axis scale to use"""
    yscale: Literal["linear", "log"] = "log"
    """Select the y-axis scale to use"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=["-i"])] = False
    """Show the plot in a window"""

    def run(self):
        import pint_xarray  # noqa
        import xarray as xr

        import matplotlib.pyplot as plt

        from nautilus_astrochem.utils.xarray_support import (
            convert_to_proper_units,
            enable_grid,
            select_time,
            select_spatial,
            select_species,
            enable_pint_matplotlib_support,
        )

        enable_pint_matplotlib_support()

        filename = self.filename or "output.nc"

        ds = convert_to_proper_units(xr.open_dataset(filename)["abundances"])
        ds = select_time(ds, self.t, self.tmin, self.tmax)
        ds = select_spatial(ds, self.x)
        ds = select_species(ds, self.species)

        fg = ds.plot(
            x=self.xaxis,
            col=self.col,
            row=self.row,
            hue=self.hue,
            xscale=self.xscale,
            yscale=self.yscale,
        )

        enable_grid(fg)

        plt.gcf().savefig(f"abundances.{self.ext}", dpi=300)
        if self.interactive is True:
            plt.show()


@dataclass
class PlotMajorReactions:
    species: str
    """Species we want to display"""

    x: Annotated[int | None, tyro.conf.arg(aliases=["-x"])] = None
    """Index of the desired spatial point"""

    filename: Annotated[Path | None, tyro.conf.arg(aliases=["-f"])] = None
    """Optional path of the netCDF input file"""

    n: Annotated[int, tyro.conf.arg(aliases=["-n"])] = 5

    percent: bool = True
    """Plot the rates as percentages"""

    ext: str = "png"
    """The extension for the output files"""

    col: Literal["spatial", "species"] = "spatial"
    """Select the faceting to use for columns"""
    row: Literal["spatial", "species"] = "species"
    """Select the faceting to use for rows"""

    xscale: Literal["linear", "log"] = "log"
    """Select the x-axis scale to use"""
    yscale: Literal["linear", "log"] = "linear"
    """Select the y-axis scale to use"""

    interactive: Annotated[bool, tyro.conf.arg(aliases=["-i"])] = False
    """Show the plot in a window"""

    def run(self):
        import pint_xarray  # noqa

        import xarray as xr

        import matplotlib.pyplot as plt

        from nautilus_astrochem.utils.xarray_support import (
            convert_to_proper_units,
            enable_grid,
            get_species_rate,
            select_spatial,
            enable_pint_matplotlib_support,
        )

        enable_pint_matplotlib_support()

        filename = self.filename or "output.nc"

        d = xr.open_datatree(filename)
        if "rates" not in d:
            raise ValueError("""Rates not found in the netCDF file.
            You must run `nautilus-astrochem run-rates` before plotting major reactions.
            """)

        d = select_spatial(d, self.x)
        cached_rates = {}
        global_ymax = 0
        global_ymin = float("inf")

        for i, kind in enumerate(["production", "destruction"]):
            rates = get_species_rate(d, kind, self.species, self.n, self.percent)
            rates = convert_to_proper_units(rates)
            cached_rates[kind] = rates
            global_ymax = max(global_ymax, rates.max().item())
            global_ymin = min(global_ymin, rates.min().item())

        figures = []
        for i, kind in enumerate(["production", "destruction"]):
            rates = cached_rates[kind]

            if self.percent is True:
                rates.attrs["units"] = "%"

            if self.percent is True:
                if self.yscale == "log":
                    ylim = (global_ymin / 2, global_ymax * 2)
                else:
                    ylim = (0, 100)
            else:
                if self.yscale == "log":
                    ylim = (global_ymin / 2, global_ymax * 2)
                else:
                    ylim = (0, global_ymax * 1.1)

            fg = rates.plot(
                x="time",
                hue="reactions",
                col=self.col,
                row=self.row,
                xscale=self.xscale,
                yscale=self.yscale,
                size=5,
                aspect=1.6,
                ylim=ylim,
            )

            # make room for the legend and title
            fg.fig.subplots_adjust(top=0.9, right=0.65)

            enable_grid(fg)

            fg.fig.suptitle(
                f"Main {kind} reactions for {self.species} (sorted by decreasing maximum rate)",
                y=0.98,
                fontsize=13,
            )

            fg.fig.savefig(
                f"major_{kind}_{self.species}.{self.ext}", bbox_inches="tight", dpi=300
            )
            if self.interactive is True:
                figures.append(fg.fig)

        # After the loop, show all figures at once
        if self.interactive is True and figures:
            plt.show()

        # Close all figures after the interactive session ends
        plt.close("all")
