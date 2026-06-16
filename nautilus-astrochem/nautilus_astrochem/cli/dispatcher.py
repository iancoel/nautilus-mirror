"""Entrypoint for the CLI, allowing dispatch to the appropriate subcommand.
Allow properly documenting CLI options.
"""

from typing import Annotated

import tyro
from loguru import logger

from nautilus_astrochem.cli.plot import PlotAbundances, PlotMajorReactions

from .clean import Clean
from .init import Init
from .run_nautilus_code import Run
from .run_nautilus_rates import RunRates
from .version import Version

Plot = Annotated[
    Annotated[PlotAbundances, tyro.conf.subcommand(name='abundances')]
    | Annotated[PlotMajorReactions, tyro.conf.subcommand(name='reactions')],
    tyro.conf.subcommand(name='plot', description='Plot operations.'),
]


def main():
    cli_args = tyro.cli(Run | RunRates | Plot | Clean | Version | Init)
    logger.debug(cli_args)

    cli_args.run()


if __name__ == '__main__':
    main()
