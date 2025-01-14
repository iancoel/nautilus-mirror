from pathlib import Path
from typing import Self

from pydantic import BaseModel

from ..._config.line_format_input import abundances_format
from ..._utils import FileContentByLine
from ..._utils.typing import Str11


class AbundanceLine(BaseModel):
    name: Str11
    abundance: float

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(abundances_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(**dict(zip(cls.model_fields.keys(), l)))


class Abundances(FileContentByLine[AbundanceLine]):
    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        return cls.from_file(d / 'abundances.in')

    @classmethod
    def from_file(cls, file: Path) -> Self:
        return super().from_file(file, AbundanceLine)
