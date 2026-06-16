import os
import shutil
import subprocess  # noqa: S404
from pathlib import Path
from subprocess import CompletedProcess  # noqa: S404

from loguru import logger


def check_output_file_exists(filename: Path | None) -> Path:
    """Check if the output file exists and return the filename applying default if needed."""

    if filename is None:
        filename = Path('output.nc')

    if not filename.exists():
        msg = f'Output file `{filename}` not found. Please run `nautilus-astrochem run` first.'
        raise FileNotFoundError(msg)

    return filename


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
