from __future__ import annotations

from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from pathlib import Path


def check_output_file_exists(filename: Path) -> None:
    """Check if the output file exists and return the filename applying default if needed."""
    if not filename.exists():
        msg = f'Output file `{filename}` not found. Please run `nautilus-astrochem run` first.'
        raise FileNotFoundError(msg)


def check_output_file_not_locked(filename: Path) -> None:
    """Check if the file is locked"""
    import fcntl

    if not filename.exists():
        return

    with filename.open('rb') as f:
        try:
            # Try to acquire a lock on the file
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)

            # If succeeded, release the lock
            fcntl.flock(f, fcntl.LOCK_UN)
        except BlockingIOError as e:
            msg = f"""Output file `{filename}` is locked.
Please close the file and try again.
(Maybe you opened it in xarray, call `.close()`)
"""
            raise BlockingIOError(msg) from e
        else:
            # If no exception was raised, the file is not locked
            return


def check_network_present(network: Path) -> None:
    if not network.is_dir():
        msg = f'Network directory not found: `{network}`'
        raise NotADirectoryError(msg)

    network_files = (
        'gas_species.in',
        'grain_species.in',
        'gas_reactions.in',
        'grain_reactions.in',
        'surface_parameters.in',
    )

    missing_files = [f for f in network_files if not (network / f).exists()]

    if missing_files:
        listing = '\n'.join(f'\t- {f}' for f in missing_files)
        msg = f'Missing network files in `{network}`:\n{listing}'
        raise FileNotFoundError(msg)
