"""Entrypoint for the CLI, allowing dispatch to the appropriate subcommand.
Allow properly documenting CLI options.
"""

import os
import sys

from loguru import logger
from nautilus_astrochem_code import nautilus_code, nautilus_rates
from tyro.extras import SubcommandApp

from .ascii_write import app_ascii_write
from .clean import clean as app_clean
from .completion import app_completion
from .init import nautilus_init
from .plot import app_plot
from .version import nautilus_version

app = SubcommandApp()


def main():
    enable_traceback: bool = (
        bool(val) if (val := os.environ.get('NAUTILUS_ASTROCHEM_PYTHON_TRACEBACK')) is not None else False
    )

    if enable_traceback is False:
        logger.remove()
        logger.add(sys.stderr, format='<level>{level} - {message}</level>')

    app.command(nautilus_code, name='run')  # pyright: ignore[reportCallIssue, reportArgumentType]
    app.command(nautilus_rates, name='run-rates')  # pyright: ignore[reportCallIssue, reportArgumentType]

    app.command(app_plot, name='plot', help='Plot data from output.')
    app.command(app_ascii_write, name='write-ascii', help='Write data to ascii.')

    app.command(app_clean, name='clean')  # pyright: ignore[reportCallIssue, reportArgumentType]

    app.command(nautilus_init, name='init')  # pyright: ignore[reportCallIssue, reportArgumentType]
    # app.command(app_network, name='network', help='Manage chemistry networks using OCI artifacts. [BETA]')  # ruff: ignore[commented-out-code]

    app.command(app_completion(app), name='completion')  # pyright: ignore[reportCallIssue, reportArgumentType]

    app.command(nautilus_version, name='version')  # pyright: ignore[reportCallIssue, reportArgumentType]

    try:
        app.cli(prog='nautilus-astrochem')
    except Exception as e:
        if enable_traceback is True:
            raise

        logger.error(f'{type(e).__name__}: {e}')
        sys.exit(1)


if __name__ == '__main__':
    main()
