"""Launchers for the bundled NAUTILUS Fortran executables.

To support macOS, the binary needs to be contained into the python lib directory,
 as previously there were put into the bin directory.
They are now exposed through entrypoints scripts that directly invoke them from the package.

The added benefit is that the code python and fortran are recompiled when importing or executing the scripts.
"""

from __future__ import annotations

import os
import sys
from contextlib import contextmanager
from importlib import resources
from typing import TYPE_CHECKING, Literal

from loguru import logger

if TYPE_CHECKING:
    from collections.abc import Generator
    from pathlib import Path


def setup_loguru():
    """Setup loguru for short log messages."""
    logger.remove()
    logger.add(sys.stderr, format='<level>{message}</level>')


def get_version() -> str:
    """Get the version of the package."""
    import importlib.metadata

    return importlib.metadata.version('nautilus-astrochem-code')


@contextmanager
def get_nautilus_binary(binary_name: Literal['nautilus_code', 'nautilus_rates_netcdf']) -> Generator[Path]:
    """Get the path to a nautilus binary from the package.

    Log the path and version of the binary.
    """
    binary = resources.files(__package__).joinpath(binary_name)
    with resources.as_file(binary) as bin_path:
        if not os.access(bin_path, os.X_OK):
            bin_path.chmod(0o755)

        logger.debug(f'Using `{binary_name}` -> {bin_path} [{get_version()}]')
        yield bin_path


def _invoke_nautilus_binary(binary_name: Literal['nautilus_code', 'nautilus_rates_netcdf']) -> None:
    """Invoke a nautilus binary by reusing the current process."""
    with get_nautilus_binary(binary_name) as bin_path:
        bin_str = str(bin_path)
        # replace this process rather than spawning a child:
        # correct exit code, correct signal forwarding (Ctrl+C, SIGTERM), no double process
        os.execv(bin_str, [bin_str, *sys.argv[1:]])  # ruff: ignore[start-process-with-no-shell]


def invoke_nautilus_code() -> None:
    """Entrypoint for the nautilus_code binary."""
    setup_loguru()

    _invoke_nautilus_binary('nautilus_code')


def invoke_nautilus_rates() -> None:
    """Entrypoint for the nautilus_rates_netcdf binary."""
    setup_loguru()

    _invoke_nautilus_binary('nautilus_rates_netcdf')
