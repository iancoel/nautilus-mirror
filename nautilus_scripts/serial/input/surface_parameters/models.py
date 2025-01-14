from pathlib import Path
from typing import Literal, Self, TextIO, TypeAlias

from pydantic import BaseModel

from ..._config.line_format_input import surface_parameters_format
from ..._utils import FileContentByLine
from ..._utils.typing import Str11


class SurfaceParametersLine(BaseModel):
    spec: Str11
    mmH: int
    ED: float  # K
    Eb: float  # K
    dHf: float  # kcal/mol

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(surface_parameters_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(**dict(zip(cls.model_fields.keys(), l)))


class SurfaceParameters(FileContentByLine[SurfaceParametersLine]):
    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        return cls.from_file(d / 'surface_parameters.in')

    @classmethod
    def from_file(cls, file: Path) -> Self:
        return super().from_file(file, SurfaceParametersLine)
