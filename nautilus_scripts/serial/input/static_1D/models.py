from pathlib import Path
from typing import Literal, Self, TextIO, TypeAlias

from pydantic import BaseModel

from ..._config.line_format_input import static1D_format
from ..._utils import FileContentByLine


class Static1DLine(BaseModel):
    distance: float  # AU
    H_gas_density: float  # part/cm^3
    gas_temperature: float  # K
    visual_extension: float  # mag
    dust_temperature: float  # K
    inv_abundance_grain: float
    AV_NH_ratio: float
    grain_radius: float  # cm
    zeta_H2: float

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(static1D_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(**dict(zip(cls.model_fields.keys(), l)))


class Static1D(FileContentByLine[Static1DLine]):
    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        return cls.from_file(d / '1D_static.dat')

    @classmethod
    def from_file(cls, file: Path) -> Self:
        return super().from_file(file, Static1DLine)
