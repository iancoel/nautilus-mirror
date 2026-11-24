from __future__ import annotations

import shutil
from dataclasses import dataclass
from pathlib import Path
from typing import Annotated

import tyro
from loguru import logger


def clean(p: Annotated[NautilusClean, tyro.conf.arg(name='')]):
    """Clean intermediary files from a nautilus simulation.
    Only if `parameters.in` exist.
    """
    logger.trace(p)

    def guard():
        """Ensure that the current directory is safe to be processed."""
        guard_file = p.directory / 'parameters.in'
        if guard_file.exists():
            return

        msg = f'`{guard_file}` not found. Maybe not a nautilus directory, better be safe.'
        raise FileNotFoundError(msg)

    # Check if the current directory is a nautilus directory.
    guard()

    file_patterns = [
        '*.out',
        '*.tmp',
        '*.percentage',
        '*.reaction',
        '*.pdf',
        '*.sh.*',
    ]
    directories = ['ab', 'col_dens', 'rates', 'struct']

    for pattern in file_patterns:
        for file in p.directory.glob(pattern):
            Path(file).unlink()

    for d in directories:
        d_ = p.directory / d
        if d_.is_dir():
            shutil.rmtree(d)


@dataclass
class NautilusClean:
    directory: Annotated[Path, tyro.conf.arg(aliases=['-d'])] = Path()
