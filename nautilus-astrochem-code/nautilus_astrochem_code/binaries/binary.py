"""This submodule take care of properly exposing the binary from the nautilus astrochemistry code.
From the proper cli api for their arguments to their invocation as subprocess or inplace.
"""

from __future__ import annotations

import os
from contextlib import contextmanager
from typing import TYPE_CHECKING, Literal, NoReturn, assert_never, overload

from loguru import logger

if TYPE_CHECKING:
    from collections.abc import Generator
    from pathlib import Path
    from subprocess import CompletedProcess

__all__ = ('NautilusBinary', 'get_nautilus_binary', 'invoke_binary')

NautilusBinary = Literal['nautilus_code', 'nautilus_rates', 'nautilus_rates_netcdf']
"""Available binaries from the nautilus astrochemistry code."""

NautilusAsciiBinary = Literal[
    'nautilus_outputs', 'nautilus_select_outputs', 'nautilus_major_reactions', 'nautilus_trace_major'
]


def get_version() -> str:
    """Get the version of the package."""
    import importlib.metadata

    return importlib.metadata.version('nautilus-astrochem-code')


@contextmanager
def get_nautilus_binary(binary_name: NautilusBinary | NautilusAsciiBinary) -> Generator[Path]:
    """Get the path to a nautilus binary from the package.

    Log the path and version of the binary.
    """
    from importlib import resources

    binary = resources.files(__package__).joinpath(binary_name)
    with resources.as_file(binary) as bin_path:
        if not os.access(bin_path, os.X_OK):
            bin_path.chmod(0o755)

        logger.debug(f'Using `{binary_name}` -> {bin_path} [{get_version()}]')
        yield bin_path


@overload
def invoke_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary, args: list[str], *, dry: bool, use_subprocess: Literal[True]
) -> CompletedProcess[str]: ...


@overload
def invoke_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary, args: list[str], *, dry: bool, use_subprocess: Literal[False]
) -> NoReturn: ...


def invoke_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary, args: list[str], *, dry: bool, use_subprocess: bool
) -> CompletedProcess[str]:
    """Allow to invoke a `NautilusBinary`."""
    import subprocess  # ruff: ignore[suspicious-subprocess-import]
    import sys

    with get_nautilus_binary(binary_name) as bin_path:
        logger.debug(f'With: {args}')
        bin_str = str(bin_path)

        match use_subprocess:
            case True:
                if dry is True:
                    return subprocess.CompletedProcess(args=[bin_str, *args], returncode=0)

                return subprocess.run([bin_str, *args], capture_output=False, text=True, check=True)  # ruff: ignore[subprocess-without-shell-equals-true]
            case False:
                if dry is True:
                    return sys.exit(0)
                # replace this process rather than spawning a child:
                # correct exit code, correct signal forwarding (Ctrl+C, SIGTERM), no double process
                return os.execv(bin_str, [bin_str, *args])  # ruff: ignore[start-process-with-no-shell]
            case _:
                assert_never(use_subprocess)
