from __future__ import annotations

import itertools
import tempfile
from contextlib import contextmanager
from pathlib import Path
from typing import TYPE_CHECKING, ClassVar, Self

import numpy as np
from pydantic import BaseModel, ConfigDict, model_validator
from pydantic_numpy import (  # pyright: ignore[reportMissingTypeStubs]
    np_array_pydantic_annotated_typing,  # ruff: ignore[typing-only-third-party-import]
)

if TYPE_CHECKING:
    from collections.abc import Generator, Iterator
    from io import TextIOWrapper


class StructureEvolution(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        validate_default=True,
        extra='forbid',
        revalidate_instances='never',
    )

    time: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """Time (yr)"""
    magnitude: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """log(Av) (mag)"""
    density: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """log(n) (cm-3)"""
    gas_temperature: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """log(T) (K)"""
    grain_temperature: np_array_pydantic_annotated_typing(dimensions=1) | None = None  # pyright: ignore[reportInvalidTypeForm]
    """log(T) (K)"""

    @model_validator(mode='after')
    def validate_shape(self) -> Self:
        # Use `self.time` as shape reference
        sh = self.time.shape

        if self.magnitude.shape != sh:
            msg = 'Magnitude must have same shape as time'
            raise ValueError(msg)
        if self.density.shape != sh:
            msg = 'Density must have same shape as time'
            raise ValueError(msg)
        if self.gas_temperature.shape != sh:
            msg = 'Gas temperature must have same shape as time'
            raise ValueError(msg)
        if self.grain_temperature is not None and self.grain_temperature.shape != sh:
            msg = 'Grain temperature must have same shape as time'
            raise ValueError(msg)

        return self

    @model_validator(mode='after')
    def validate_first_time_values(self) -> Self:
        if self.time[0] != 0.0:  # ruff: ignore[float-equality-comparison]
            msg = 'First time value must be zero'
            raise Warning(msg)

        return self

    @model_validator(mode='after')
    def validate_values(self) -> Self:
        if np.any(self.density < 0):
            msg = 'Density must be non-negative'
            raise ValueError(msg)
        if np.any(self.gas_temperature < 0):
            msg = 'Gas temperature must be non-negative'
            raise ValueError(msg)
        if self.grain_temperature is not None and np.any(self.grain_temperature < 0):
            msg = 'Grain temperature must be non-negative'
            raise ValueError(msg)

        return self

    def iter_values(self) -> Iterator[tuple[float, float, float, float, float | None]]:
        """Allow to iterate values grouped by time"""
        grain_temperature = (
            itertools.repeat(None, self.time.size) if self.grain_temperature is None else self.grain_temperature
        )

        yield from zip(self.time, self.magnitude, self.density, self.gas_temperature, grain_temperature, strict=False)

    @contextmanager
    def as_file(self, *, delete: bool = True) -> Generator[Path]:
        """Yield the path to a temporary file for `abundances.in`.
        The file is deleted when the context manager exits.

        'delete' -- whether the file is automatically deleted (default True).
        """

        with tempfile.NamedTemporaryFile(encoding='utf-8', mode='w', delete_on_close=False, delete=delete) as fp:
            fp.writelines(generate_struct_evol_content(self))
            fp.close()

            yield Path(fp.name)

    @classmethod
    def from_file(cls, path: str | Path) -> StructureEvolution:
        """Parse a `abundances.in` file into a `Abundances` instance."""
        with Path(path).open(encoding='utf-8') as f:
            return parse_struct_evol_content(f)


def generate_struct_evol_content(ab: StructureEvolution) -> Iterator[str]:
    yield '! time    log(Av)    log(n)    log(T)\n'
    yield '! (yr)   (mag)      (cm-3)    (K)\n'

    def line(
        time: float, magnitude: float, density: float, gas_temperature: float, grain_temperature: float | None
    ) -> str:
        end_line = '\n'

        if grain_temperature is not None:
            end_line = f' {grain_temperature:3e}{end_line}'

        return f'{time:.3e} {magnitude:.3e} {density:.3e} {gas_temperature:.3e}{end_line}'

    yield from itertools.starmap(line, ab.iter_values())


def parse_struct_evol_content(f: TextIOWrapper) -> StructureEvolution:
    # Read the file using numpy
    raw = np.genfromtxt(f, comments='!')

    if raw.ndim != 2:  # ruff: ignore[magic-value-comparison]
        msg = 'Dimension must  be 2D'
        raise ValueError(msg)

    if raw.shape[1] not in {4, 5}:
        msg_0 = ' Must have 4 or 5 columns'
        raise ValueError(msg_0)

    return StructureEvolution(
        time=raw[:, 0],
        magnitude=raw[:, 1],
        density=raw[:, 2],
        gas_temperature=raw[:, 3],
        grain_temperature=raw[:, 4] if raw.shape[1] == 5 else None,  # ruff: ignore[magic-value-comparison]
    )
