from typing import TextIO
from collections.abc import Iterator


def read_fortran_lines(f: TextIO) -> Iterator[str]:
    """Iterate over the line of a file, skipping or stripping comments."""
    for line in f:
        # Take what's before `!`.
        line = line.split('!')[0].strip()

        if not line:
            continue

        yield line
