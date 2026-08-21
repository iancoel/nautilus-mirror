"""Launchers for the bundled NAUTILUS Fortran executables.

To support macOS, the binary needs to be contained into the python lib directory,
 as previously there were put into the bin directory.
They are now exposed through entrypoints scripts that directly invoke them from the package.

The added benefit is that the code python and fortran are recompiled when importing or executing the scripts.
They also benefit from the nice cli interface.
"""

from __future__ import annotations

import sys

import tyro
from loguru import logger


def setup_loguru():
    """Setup loguru for short log messages."""
    logger.remove()
    logger.add(sys.stderr, format='<level>{message}</level>')


def _invoke_nautilus_code():  # pyright: ignore[reportUnusedFunction]
    from .binaries.nautilus_code import NautilusCode, nautilus_code

    setup_loguru()

    p = tyro.cli(
        NautilusCode,
        config=(tyro.conf.OmitArgPrefixes,),
        prog='nautilus_code',
        description="""Call `nautilus_code`.""",
    )
    p.subprocess = False
    p._allow_sideload = True  # ruff: ignore[private-member-access]  # pyright: ignore[reportPrivateUsage]

    nautilus_code(p)


def _invoke_nautilus_rates():  # pyright: ignore[reportUnusedFunction]
    from .binaries.nautilus_rates import NautilusRates, nautilus_rates

    setup_loguru()

    p = tyro.cli(
        NautilusRates,
        config=(tyro.conf.OmitArgPrefixes,),
        prog='nautilus_rates',
        description="""Call `nautilus_rates`.""",
    )
    p.subprocess = False
    p._allow_sideload = True  # ruff: ignore[private-member-access]  # pyright: ignore[reportPrivateUsage]

    nautilus_rates(p)


def _invoke_nautilus_outputs():  # pyright: ignore[reportUnusedFunction]
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    setup_loguru()

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_outputs', allow_sideload=True)


def _invoke_nautilus_select_outputs():  # pyright: ignore[reportUnusedFunction]
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    setup_loguru()

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_select_outputs', allow_sideload=True)


def _invoke_nautilus_major_reactions():  # pyright: ignore[reportUnusedFunction]
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    setup_loguru()

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_major_reactions', allow_sideload=True)


def _invoke_nautilus_trace_major():  # pyright: ignore[reportUnusedFunction]
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    setup_loguru()

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_trace_major', allow_sideload=True)
