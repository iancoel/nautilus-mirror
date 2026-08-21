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


def get_sideloaded_nautilus_binary(binary_name: NautilusBinary | NautilusAsciiBinary, build_dir: Path) -> Path:
    logger.warning(f'Sideloading `{binary_name}` -> {build_dir} [from NAUTILUS_ASTROCHEM_BUILD_DIR]')

    bin_path = build_dir / 'src' / binary_name

    if not bin_path.is_file():
        msg = f'`NAUTILUS_ASTROCHEM_BUILD_DIR` set to `{build_dir}`, but `{bin_path}` was not found.'
        raise FileNotFoundError(msg)

    if not os.access(bin_path, os.X_OK):
        bin_path.chmod(0o755)

    return bin_path


@contextmanager
def get_nautilus_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary, *, allow_sideload: bool = False
) -> Generator[Path]:
    """Get the path to a nautilus binary.

    If `allow_sideload` is set and `NAUTILUS_ASTROCHEM_BUILD_DIR` is set, sideload the binary
    from that user-managed meson build directory, instead of the one bundled in the package.
     Useful during development to pick up a Fortran rebuild without reinstalling the python package.

    `allow_sideload` is only ever set by `nautilus_astrochem_code`'s own CLI entrypoints: downstream
    consumers are unable to enable it, so their users cannot sideload binaries regardless
    of environment variables set on their machine.

    Otherwise, fall back to the binary bundled with the package.
    Log the path and version of the binary.
    """
    from pathlib import Path

    # Fast path: if sideload is allowed and build dir is set, use that
    if allow_sideload is True and (build_dir := os.getenv('NAUTILUS_ASTROCHEM_BUILD_DIR')) is not None:
        yield get_sideloaded_nautilus_binary(binary_name, Path(build_dir))
        return

    from importlib import resources

    binary = resources.files(__package__).joinpath(binary_name)
    with resources.as_file(binary) as bin_path:
        if not os.access(bin_path, os.X_OK):
            bin_path.chmod(0o755)

        logger.debug(f'Using `{binary_name}` -> {bin_path} [{get_version()}]')
        yield bin_path


@overload
def invoke_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary,
    args: list[str],
    *,
    dry: bool,
    use_subprocess: Literal[True],
    allow_sideload: bool,
) -> CompletedProcess[str]: ...


@overload
def invoke_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary,
    args: list[str],
    *,
    dry: bool,
    use_subprocess: Literal[False],
    allow_sideload: bool,
) -> NoReturn: ...


def invoke_binary(
    binary_name: NautilusBinary | NautilusAsciiBinary,
    args: list[str],
    *,
    dry: bool,
    use_subprocess: bool,
    allow_sideload: bool = False,
) -> CompletedProcess[str]:
    """Allow invoking a binary matching `NautilusBinary | NautilusAsciiBinary` with its arguments.

    The other flags allow controlling the invocations.
    """
    import subprocess  # ruff: ignore[suspicious-subprocess-import]
    import sys

    with get_nautilus_binary(binary_name, allow_sideload=allow_sideload) as bin_path:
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
