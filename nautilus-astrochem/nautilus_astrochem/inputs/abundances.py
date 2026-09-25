from __future__ import annotations

import tempfile
from contextlib import contextmanager
from pathlib import Path
from typing import TYPE_CHECKING, ClassVar, Self

from pydantic import BaseModel, ConfigDict, model_validator
from pyvalem.formula import FormulaParseError  # pyright: ignore [reportMissingTypeStubs]

from .species import Species

if TYPE_CHECKING:
    from collections.abc import Generator, Iterable, Iterator
    from io import TextIOWrapper


class Abundances(BaseModel):
    """Store a mapping between species and their abundance in relative abundances with respect to Hydrogen"""

    model_config: ClassVar[ConfigDict] = ConfigDict(
        validate_default=True,
        extra='forbid',
        revalidate_instances='never',
    )

    map: dict[str, float] = {}
    """Map of species to abundances in relative abundances with respect to Hydrogen"""

    @property
    def species(self) -> tuple[str, ...]:
        """List of species for which the abundance is specified"""
        return tuple(self.map.keys())

    @model_validator(mode='after')
    def validate_species_names(self) -> Self:
        species = ''
        try:
            for species in self.map:
                _ = Species(species)
        except FormulaParseError as err:
            msg = f'Invalid species name `{species}`'
            raise ValueError(msg) from err

        return self

    @model_validator(mode='after')
    def validate_abundances(self) -> Self:
        for species, ab in self.map.items():
            if ab < 0.0:
                msg = f'`{species}` abundance `{ab}` is negative'
                raise ValueError(msg)

        return self

    @contextmanager
    def as_file(self, *, delete: bool = True) -> Generator[Path]:
        """Yield the path to a temporary file for `abundances.in`.
        The file is deleted when the context manager exits.

        'delete' -- whether the file is automatically deleted (default True).
        """

        with tempfile.NamedTemporaryFile(encoding='utf-8', mode='w', delete_on_close=False, delete=delete) as fp:
            fp.writelines(generate_abundances_content(self.map.items()))
            fp.close()

            yield Path(fp.name)

    @classmethod
    def from_file(cls, path: str | Path) -> Abundances:
        """Parse a `abundances.in` file into a `Abundances` instance."""
        with Path(path).open(encoding='utf-8') as f:
            return parse_abundances_content(f)


def generate_abundances_content(ab: Iterable[tuple[str, float]]) -> Iterator[str]:
    yield """! Abundances in relative abundances with respect to Hydrogen
"""

    yield from (f'{key:13} = {val:.3E} !\n' for key, val in ab)


def parse_abundances_content(f: TextIOWrapper) -> Abundances:
    # Transform file as dict of keys -> values.
    raw_values: dict[str, float] = {}
    for raw_line in f:
        line = raw_line.split('!', 1)[0]

        if '=' not in line or line.strip() == '':
            continue

        # Extract key, value
        key, _, value = line.partition('=')
        key = key.strip()
        value = float(value.strip().replace('D', 'E').replace('d', 'e'))

        raw_values[key] = value

    return Abundances(map=raw_values)
