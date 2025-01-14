from pathlib import Path
from typing import Generic, Type, TypeVar

from pydantic import BaseModel

from .io import read_fortran_lines


LineType = TypeVar('LineType')


class FileContentByLine(BaseModel, Generic[LineType]):
    lines: list[LineType]

    @classmethod
    def from_file(cls, file: Path, line_type: Type[LineType]):
        with open(file, mode='r') as f:
            return cls(lines=[line_type.from_line(line)
                              for line in read_fortran_lines(f)])

    @property
    def nb_lines(self) -> int:
        return len(self.lines)