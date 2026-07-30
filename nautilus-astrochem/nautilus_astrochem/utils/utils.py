from __future__ import annotations

import contextlib
import hashlib
import os
import subprocess  # ruff: ignore[suspicious-subprocess-import]
from subprocess import CompletedProcess  # ruff: ignore[suspicious-subprocess-import]
from typing import TYPE_CHECKING, Any, Literal

import tyro

if TYPE_CHECKING:
    from pathlib import Path


def check_output_file_exists(filename: Path) -> bool:
    """Check if the output file exists and return the filename applying default if needed."""
    if not filename.exists():
        msg = f'Output file `{filename}` not found. Please run `nautilus-astrochem run` first.'
        raise FileNotFoundError(msg)

    return True


def check_output_file_not_locked(filename: Path) -> bool:
    """Check if the file is locked"""
    import fcntl

    if not filename.exists():
        return True

    with filename.open('rb') as f:
        try:
            # Try to acquire a lock on the file
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)

            # If succeeded, release the lock
            fcntl.flock(f, fcntl.LOCK_UN)
        except BlockingIOError:
            return False
        else:
            # If no exception was raised, the file is not locked
            return True


def fingerprint_network(d: Path) -> str:
    """This function computes a hash for the network files."""
    if not d.exists() or not d.is_dir():
        raise NotADirectoryError

    files: list[Path] = [
        d / file
        for file in [
            'activation_energies_refs.in',
            'gas_species.in',
            'grain_species.in',
            'gas_reactions.in',
            'grain_reactions.in',
            'surface_parameters.in',
        ]
    ]

    hash = hashlib.sha256()  # ruff: ignore[builtin-variable-shadowing]

    for file in files:
        if not file.exists():
            msg = f'File `{file}` not found.'
            raise FileNotFoundError(msg)
        if not file.is_file():
            msg = f'File `{file}` is not a file.'
            raise ValueError(msg)

        with contextlib.suppress(IsADirectoryError):
            hash.update(file.read_bytes())

    if len(hexdigest := hash.hexdigest()) != 64:  # ruff: ignore[magic-value-comparison]
        msg = f'Hash length is not 64: {len(hexdigest)}'
        raise ValueError(msg)

    return hexdigest


def invoke_nautilus(
    binary_name: Literal['nautilus_code', 'nautilus_rates_netcdf'], cmd: list[str]
) -> CompletedProcess[str]:
    """
    Invoke a nautilus executable
    """

    from nautilus_astrochem_code import get_nautilus_binary

    with get_nautilus_binary(binary_name) as bin_path:
        bin_str = str(bin_path)

        return subprocess.run([bin_str, *cmd], capture_output=False, text=True, check=True)  # ruff: ignore[subprocess-without-shell-equals-true]


def tyro_env(var_name: str) -> Any:  # ruff:ignore[any-type]  # pyright: ignore[reportExplicitAny]
    """Returns tyro metadata for loading default from environment variable."""

    # From https://github.com/brentyi/tyro/issues/455#issuecomment-4202787446

    return tyro.conf.arg(default=os.environ.get(var_name, tyro.MISSING))
