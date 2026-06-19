import contextlib
import hashlib
import os
import shutil
import subprocess  # noqa: S404
from pathlib import Path
from subprocess import CompletedProcess  # noqa: S404

from loguru import logger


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

    hash = hashlib.sha256()  # noqa: A001

    for file in files:
        if not file.exists():
            msg = f'File `{file}` not found.'
            raise FileNotFoundError(msg)
        if not file.is_file():
            msg = f'File `{file}` is not a file.'
            raise ValueError(msg)

        with contextlib.suppress(IsADirectoryError):
            hash.update(file.read_bytes())

    if len(hexdigest := hash.hexdigest()) != 64:  # noqa: PLR2004
        msg = f'Hash length is not 64: {len(hexdigest)}'
        raise ValueError(msg)

    return hexdigest


def invoke_nautilus(cmd: list[str]) -> CompletedProcess[str]:
    """
    Invoke a nautilus executable, using the one from the path, or if `NAUTILUS_BUILD_DIR` is set, use the one from it.
    """
    # Get build path
    build_dir = os.environ.get('NAUTILUS_BUILD_DIR')
    if build_dir is not None:
        build_dir = Path(build_dir) if build_dir != '' else None

    binary = cmd[0]
    if build_dir is not None:
        if not build_dir.exists():
            msg = f'Build directory `{build_dir}` does not exist. Please call meson prior to `nautilus-astrochem run`.'
            raise ValueError(msg)

        # binary to run
        if not (binary := build_dir / 'src' / cmd[0]).exists():
            msg = f"""Command `{cmd[0]}` not found in build directory `{build_dir}`.
                Please compile the code prior to `nautilus-astrochem run`."""
            raise ValueError(msg)

        logger.warning(f'Running nautilus-astrochem with custom build: `{build_dir}`')
        binary = binary.as_posix()

    logger.debug(f'Using: {shutil.which(binary)}')

    return subprocess.run([binary, *cmd[1:]], capture_output=False, text=True, check=True)  # noqa: S603
