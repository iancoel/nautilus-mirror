from pathlib import Path
from typing import Literal, Self, TextIO, TypeAlias

from pydantic import BaseModel

from ..._config.line_format_input import structure_evolution_format
from ..._utils import FileContentByLine


class StructureEvolutionLine(BaseModel):
    time: float  # yr
    log_Av: float  # mag
    log_n: float  # cm-3
    log_T: float  # K

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(structure_evolution_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(**dict(zip(cls.model_fields.keys(), l)))


class StructureEvolution(FileContentByLine[StructureEvolutionLine]):
    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        return cls.from_file(d / 'structure_evolution.dat')

    @classmethod
    def from_file(cls, file: Path) -> Self:
        return super().from_file(file, StructureEvolutionLine)
