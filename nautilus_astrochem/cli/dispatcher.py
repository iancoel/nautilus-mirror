"""
Shim for `nautilus_code`, allowing to document the cli arguments.
"""

import glob
import os
import shutil
import sys
from pathlib import Path

from dataclasses import dataclass
from typing import Annotated
import tyro
from loguru import logger
from nautilus_astrochem.cli.plot import PlotAbundances

XARRAY_LEVEL = "XARRAY"


def _configure_logging():
    try:
        logger.level(XARRAY_LEVEL, no=22, color="<cyan>")
    except ValueError:
        pass

    logger.remove()
    logger.add(
        sys.stderr,
        filter=lambda record: record["level"].name != XARRAY_LEVEL,
    )
    logger.add(
        sys.stderr,
        format="| {level: <10} | {message}",
        filter=lambda record: record["level"].name == XARRAY_LEVEL,
    )


@dataclass
class Run:
    """Call `nautilus_code`.
    `parameters.in` will be looked up in the current directory.
    """

    network: Path | None = None
    """Optional path to a network directory"""

    abundances: Path | None = None
    """Optional path to an abundances file"""

    structure_evolution: Path | None = None
    """Optional path to a structure evolution file"""
    oneD_static: Annotated[Path | None, tyro.conf.arg(name="1D-static")] = None
    """Optional path to a 1D static file"""

    output: Path | None = None
    """Optional path of the netCDF output file"""

    def run(self):
        binary = "nautilus_code"
        cmd = [
            binary,
        ]

        if (network := self.network) is not None:
            if not network.is_dir():
                raise NotADirectoryError(f"Network directory not found: `{network}`")

            logger.info(f"Using network directory at: `{network}`.")
            cmd.append(f"--network={network}")

        if (abundances := self.abundances) is not None:
            if not abundances.is_file():
                raise FileNotFoundError(f"Abundances file not found: `{abundances}`")

            logger.info(f"Using abundances file at: `{abundances}`.")
            cmd.append(f"--abundances={abundances}")

        if (structure_evolution := self.structure_evolution) is not None:
            if not structure_evolution.is_file():
                raise FileNotFoundError(
                    f"Structure evolution file not found: `{structure_evolution}`."
                )

            logger.info(f"Using structure evolution file at: `{structure_evolution}`.")
            cmd.append(f"--structure_evolution={structure_evolution}")

        if (oneD_static := self.oneD_static) is not None:
            if not oneD_static.is_file():
                raise FileNotFoundError(f"1D static file not found: `{oneD_static}`.")

            logger.info(f"Using 1D static file at: `{oneD_static}`.")
            cmd.append(f"--1D-static={oneD_static}")

        if (output := self.output) is not None:
            logger.info(f"Using output file at: `{output}`.")
            logger.warning("Will force netCDF output.")
            cmd.append(f"--output={output}")

        return os.execvp(binary, cmd)


@dataclass
class Rates:
    """Call `nautilus_rates`."""

    filename: Annotated[Path | None, tyro.conf.arg(aliases=["-f"])] = None
    """Optional path of the netCDF input file"""

    def run(self):
        binary = "nautilus_rates_netcdf"
        cmd = [
            binary,
        ]

        if (filename := self.filename) is not None:
            cmd.append(filename.as_posix())

        return os.execvp(binary, cmd)


@dataclass
class Clean:
    """Clean intermediary files from a nautilus simulation.
    Only `parameters.in` exist.
    """

    def run(self):
        def guard():
            """Ensure that the current directory is safe to be processed."""
            guard_file = "parameters.in"
            if Path(guard_file).exists():
                return

            raise FileNotFoundError(
                f"`{guard_file}` not found. Maybe not a nautilus directory, better be safe."
            )

        # Check if the current directory is a nautilus directory.
        guard()

        file_patterns = [
            "*.out",
            "*.tmp",
            "*.percentage",
            "*.reaction",
            "*.pdf",
            "*.sh.*",
        ]
        directories = ["ab", "struct"]

        for pattern in file_patterns:
            for file in glob.glob(pattern, recursive=False):
                Path(file).unlink()

        for dir in directories:
            dir = Path(dir)
            if dir.is_dir():
                shutil.rmtree(dir)


@dataclass
class PlotTrace:
    species: str | list[str]

    input: Path | None = None
    """Optional path of the netCDF input file"""

    def run(self): ...


Plot = Annotated[
    Annotated[PlotAbundances, tyro.conf.subcommand(name="abundances")]
    | Annotated[PlotTrace, tyro.conf.subcommand(name="trace")],
    tyro.conf.subcommand(name="plot", description="Plot operations."),
]


def main():
    _configure_logging()
    cli_args = tyro.cli(Run | Rates | Plot | Clean)
    logger.debug(cli_args)
    cli_args.run()


if __name__ == "__main__":
    main()
