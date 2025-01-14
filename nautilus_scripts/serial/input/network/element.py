from pathlib import Path
from typing import Self, TypeAlias

from pydantic import BaseModel, conlist

from ..._config.hardcoded_values import NB_PRIME_ELEMENTS
from ..._config.line_format_input import element_format
from ..._utils.io import read_fortran_lines
from ..._utils.typing import Str11


class ElementLine(BaseModel):
    name: Str11
    mass: float  # amu

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(element_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(name=l[0], mass=l[1])


ElementList: TypeAlias = conlist(ElementLine,
                                 min_length=NB_PRIME_ELEMENTS,
                                 max_length=NB_PRIME_ELEMENTS)  # type: ignore


class Elements(BaseModel):
    items: ElementList

    @classmethod
    def from_dir(cls, d: Path) -> Self:
        return cls.from_file(file=d / 'element.in')

    @classmethod
    def from_file(cls, file: Path) -> Self:
        if not file.is_file():
            raise FileNotFoundError

        with open(file, 'r') as file:
            return cls(items=[ElementLine.from_line(line)for line in read_fortran_lines(file)])
