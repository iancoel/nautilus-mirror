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


class OneDStatic(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        validate_default=True,
        extra='forbid',
        revalidate_instances='never',
    )

    distance: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """Distance [AU]"""
    h_gas_density: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """H Gas density [part/cm^3]"""
    gas_temperature: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """Gas Temperature [K]"""
    visual_extinction: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """Visual Extinction [mag]"""
    dust_temperature: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """Dust Temperature [K]"""
    inv_grains_abundance: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """1/abundance of grains"""
    av_nh: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """AV/NH conversion factor"""
    grain_radius: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """radius of grains (cm)"""
    zetas: np_array_pydantic_annotated_typing(dimensions=1)  # pyright: ignore[reportInvalidTypeForm]
    """zeta_H2"""

    @model_validator(mode='after')
    def validate_shape(self) -> Self:
        # Use `self.distance` as shape reference
        sh = self.distance.shape

        if self.h_gas_density.shape != sh:
            msg = 'h_gas_density shape mismatch'
            raise ValueError(msg)
        if self.gas_temperature.shape != sh:
            msg = 'gas_temperature shape mismatch'
            raise ValueError(msg)
        if self.visual_extinction.shape != sh:
            msg = 'visual_extinction shape mismatch'
            raise ValueError(msg)
        if self.dust_temperature.shape != sh:
            msg = 'dust_temperature shape mismatch'
            raise ValueError(msg)
        if self.inv_grains_abundance.shape != sh:
            msg = 'inv_grains_abundance shape mismatch'
            raise ValueError(msg)
        if self.av_nh.shape != sh:
            msg = 'av_nh shape mismatch'
            raise ValueError(msg)
        if self.grain_radius.shape != sh:
            msg = 'grain_radius shape mismatch'
            raise ValueError(msg)
        if self.zetas.shape != sh:
            msg = 'zetas shape mismatch'
            raise ValueError(msg)

        return self

    @model_validator(mode='after')
    def validate_values(self) -> Self:
        if np.any(self.h_gas_density < 0):
            msg = 'h_gas_density must be non-negative'
            raise ValueError(msg)

        if np.any(self.gas_temperature < 0):
            msg = 'Gas temperature must be non-negative'
            raise ValueError(msg)
        if np.any(self.dust_temperature < 0):
            msg = 'Dust temperature must be non-negative'
            raise ValueError(msg)

        if np.any(self.inv_grains_abundance < 0):
            msg = 'inv_grains_abundance must be non-negative'
            raise ValueError(msg)

        if np.any(self.av_nh < 0):
            msg = 'av_nh must be non-negative'
            raise ValueError(msg)

        if np.any(self.grain_radius < 0):
            msg = 'Grain radius must be non-negative'
            raise ValueError(msg)

        return self

    def iter_values(self) -> Iterator[tuple[float, float, float, float, float, float, float, float, float]]:
        """Allow to iterate values grouped by distance"""

        yield from zip(
            self.distance,
            self.h_gas_density,
            self.gas_temperature,
            self.visual_extinction,
            self.dust_temperature,
            self.inv_grains_abundance,
            self.av_nh,
            self.grain_radius,
            self.zetas,
            strict=False,
        )

    @contextmanager
    def as_file(self, *, delete: bool = True) -> Generator[Path]:
        """Yield the path to a temporary file for `abundances.in`.
        The file is deleted when the context manager exits.

        'delete' -- whether the file is automatically deleted (default True).
        """

        with tempfile.NamedTemporaryFile(encoding='utf-8', mode='w', delete_on_close=False, delete=delete) as fp:
            fp.writelines(generate_one_d_static_content(self))
            fp.close()

            yield Path(fp.name)

    @classmethod
    def from_file(cls, path: str | Path) -> OneDStatic:
        """Parse a `abundances.in` file into a `Abundances` instance."""
        with Path(path).open(encoding='utf-8') as f:
            return parse_one_d_static_content(f)


def generate_one_d_static_content(one_d_static: OneDStatic) -> Iterator[str]:
    yield (
        '! Distance [AU] ; H Gas density [part/cm^3] ; Gas Temperature [K] ; Visual Extinction [mag] ;'
        ' Dust Temperature [K] ; 1/abundance of grains ; AV/NH conversion factor ; radius of grains (cm); zeta_H2\n'
    )

    def line(  # ruff: ignore[too-many-arguments, too-many-positional-arguments]
        distance: float,
        h_gas_density: float,
        gas_temperature: float,
        visual_extinction: float,
        dust_temperature: float,
        inv_grains_abundance: float,
        av_nh: float,
        grain_radius: float,
        zetas: float,
    ) -> str:
        return (
            f'{distance:.6e} {h_gas_density:.6e} {gas_temperature:.6e} {visual_extinction:.6e} {dust_temperature:.6e}'
            f' {inv_grains_abundance:.6e} {av_nh:.6e} {grain_radius:.6e} {zetas:.6e}\n'
        )

    yield from itertools.starmap(line, one_d_static.iter_values())


def parse_one_d_static_content(f: TextIOWrapper) -> OneDStatic:
    # Read the file using numpy
    raw = np.genfromtxt(f, comments='!')

    if raw.ndim != 2:  # ruff: ignore[magic-value-comparison]
        msg = 'Dimension must  be 2D'
        raise ValueError(msg)

    if raw.shape[1] != 9:  # ruff: ignore[magic-value-comparison]
        msg_0 = ' Must have 9 columns'
        raise ValueError(msg_0)

    return OneDStatic(
        distance=raw[:, 0],
        h_gas_density=raw[:, 1],
        gas_temperature=raw[:, 2],
        visual_extinction=raw[:, 3],
        dust_temperature=raw[:, 4],
        inv_grains_abundance=raw[:, 5],
        av_nh=raw[:, 6],
        grain_radius=raw[:, 7],
        zetas=raw[:, 8],
    )
