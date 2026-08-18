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


setup_loguru()


def invoke_nautilus_code():
    from .binaries import NautilusCode, nautilus_code

    p = tyro.cli(
        NautilusCode,
        config=(tyro.conf.OmitArgPrefixes,),
        prog='nautilus_code',
        description="""Call `nautilus_code`.""",
    )
    p.subprocess = False

    nautilus_code(p)


def invoke_nautilus_rates():
    from .binaries import NautilusRates, nautilus_rates

    p = tyro.cli(
        NautilusRates,
        config=(tyro.conf.OmitArgPrefixes,),
        prog='nautilus_rates',
        description="""Call `nautilus_rates`.""",
    )
    p.subprocess = False

    nautilus_rates(p)


def invoke_nautilus_outputs():
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_outputs')


def invoke_nautilus_select_outputs():
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_select_outputs')


def invoke_nautilus_major_reactions():
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_major_reactions')


def invoke_nautilus_trace_major():
    from .binaries.nautilus_ascii import nautilus_ascii_binary

    logger.warning('Using binary for nautilus ascii outputs, no cli support')

    nautilus_ascii_binary('nautilus_trace_major')
