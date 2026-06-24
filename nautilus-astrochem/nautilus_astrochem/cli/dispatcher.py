"""Entrypoint for the CLI, allowing dispatch to the appropriate subcommand.
Allow properly documenting CLI options.
"""

import os
import sys
from typing import Annotated

import tyro
from loguru import logger

from nautilus_astrochem.cli.plot import PlotAbundances, PlotElementalAbundances, PlotReactions

from .clean import Clean
from .init import Init
from .network import NetworkList, NetworkPull, NetworkPush
from .run_nautilus_code import Run
from .run_nautilus_rates import RunRates
from .version import Version

Plot = Annotated[
    Annotated[PlotAbundances, tyro.conf.subcommand(name='abundances')]
    | Annotated[PlotElementalAbundances, tyro.conf.subcommand(name='elemental-abundances')]
    | Annotated[PlotReactions, tyro.conf.subcommand(name='reactions')],
    tyro.conf.subcommand(name='plot', description='Plot operations.'),
]

Network = Annotated[
    Annotated[NetworkList, tyro.conf.subcommand(name='list')]
    | Annotated[NetworkPull, tyro.conf.subcommand(name='pull')]
    | Annotated[NetworkPush, tyro.conf.subcommand(name='push')],
    tyro.conf.subcommand(name='network', description='Manage chemistry networks using OCI artifacts. [BETA]'),
]


def main():
    enable_traceback = os.environ.get('NAUTILUS_PYTHON_TRACEBACK')
    enable_traceback: bool = bool(enable_traceback) if enable_traceback is not None else False

    if enable_traceback is False:
        logger.remove()
        logger.add(sys.stderr, filter=lambda record: record['level'].name != 'ERROR')
        logger.add(
            sys.stderr,
            format='<level>{message}</level>',
            level='ERROR',
            filter=lambda record: record['level'].name == 'ERROR',
            colorize=True,
        )

    cli_args = tyro.cli(Run | RunRates | Plot | Clean | Version | Init | Network, prog='nautilus-astrochem')
    logger.debug(cli_args)

    if enable_traceback is True:
        cli_args.run()
    else:
        try:
            cli_args.run()
        except Exception as e:  # noqa: BLE001
            logger.error(f'{type(e).__name__}: {e}')
            sys.exit(1)


if __name__ == '__main__':
    main()
