from pathlib import Path
from typing import Self

from ..._config.line_format_output import elemental_abundances_format
from ..._utils import FileContentByLine
from ...input.abundances.models import AbundanceLine


class ElementalAbundancesLine(AbundanceLine):
    mass: float  # AMU

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(elemental_abundances_format.read(line))


class ElementalAbundances(FileContentByLine[ElementalAbundancesLine]):
    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        return cls.from_file(d / 'elemental_abundances.out')

    @classmethod
    def from_file(cls, file: Path) -> Self:
        return super().from_file(file, ElementalAbundancesLine)
