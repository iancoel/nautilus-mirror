from enum import UNIQUE, IntEnum, verify
from pathlib import Path
from typing import Self, TypeAlias

from pydantic import BaseModel, conlist

from ..._config.hardcoded_values import MAX_COMPOUNDS, MAX_PRODUCTS, MAX_REACTANTS, NB_PRIME_ELEMENTS
from ..._config.line_format_input import reaction_format, species_format
from ..._utils import FileContentByLine
from ..._utils.typing import Str11
from .element import Elements


Reactants: TypeAlias = conlist(Str11,
                               min_length=MAX_REACTANTS,
                               max_length=MAX_REACTANTS)  # type: ignore
Products: TypeAlias = conlist(Str11,
                              min_length=MAX_PRODUCTS,
                              max_length=MAX_PRODUCTS)  # type: ignore


@verify(UNIQUE)
class ReactionType(IntEnum):
    REACTION_TYPE_0 = 0

    REACTION_TYPE_1 = 1

    REACTION_TYPE_2 = 2

    REACTION_TYPE_3 = 3

    REACTION_TYPE_4 = 4
    REACTION_TYPE_5 = 5
    REACTION_TYPE_6 = 6
    REACTION_TYPE_7 = 7
    REACTION_TYPE_8 = 8

    REACTION_TYPE_10 = 10
    REACTION_TYPE_11 = 11

    REACTION_TYPE_14 = 14

    REACTION_TYPE_15 = 15

    REACTION_TYPE_16 = 16

    REACTION_TYPE_17 = 17
    REACTION_TYPE_18 = 18

    REACTION_TYPE_19 = 19
    REACTION_TYPE_20 = 20

    REACTION_TYPE_30 = 30

    REACTION_TYPE_31 = 31

    REACTION_TYPE_40 = 40

    REACTION_TYPE_41 = 41

    REACTION_TYPE_66 = 66

    REACTION_TYPE_67 = 67

    REACTION_TYPE_77 = 77

    REACTION_TYPE_99 = 99


class FormulaType(IntEnum):
    FORMULA_TYPE_0 = 0
    FORMULA_TYPE_1 = 1
    FORMULA_TYPE_2 = 2
    FORMULA_TYPE_3 = 3
    FORMULA_TYPE_4 = 4
    FORMULA_TYPE_5 = 5
    FORMULA_TYPE_10 = 10
    FORMULA_TYPE_11 = 11


class IcgType(IntEnum):
    ICG_TYPE_MINUS_1 = -1
    ICG_TYPE_0 = 0
    ICG_TYPE_PLUS_1 = +1


class ReactionLine(BaseModel):
    reactants: Reactants
    products: Products
    A: float
    B: float
    C: float
    itype: ReactionType
    Tmin: int
    Tmax: int
    formula: FormulaType
    id: int

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(reaction_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(
            reactants=l[:MAX_REACTANTS],
            products=l[MAX_REACTANTS:MAX_COMPOUNDS],
            A=l[MAX_COMPOUNDS],
            B=l[MAX_COMPOUNDS + 1],
            C=l[MAX_COMPOUNDS + 2],
            itype=l[MAX_COMPOUNDS + 3],
            Tmin=l[MAX_COMPOUNDS + 4],
            Tmax=l[MAX_COMPOUNDS + 5],
            formula=l[MAX_COMPOUNDS + 6],
            id=l[MAX_COMPOUNDS + 7])


Composition: TypeAlias = conlist(int,
                                 min_length=NB_PRIME_ELEMENTS,
                                 max_length=NB_PRIME_ELEMENTS)  # type: ignore


class SpeciesLine(BaseModel):
    name: Str11
    icg: IcgType
    composition: Composition

    @classmethod
    def from_line(cls, line: str) -> Self:
        return cls.from_list(species_format.read(line))

    @classmethod
    def from_list(cls, l: list) -> Self:
        return cls(name=l[0],
                   icg=l[1],
                   composition=l[2:])


class Reaction(FileContentByLine[ReactionLine]):
    @classmethod
    def from_file(cls, file: Path):
        return super().from_file(file, ReactionLine)


class Species(FileContentByLine[SpeciesLine]):
    @classmethod
    def from_file(cls, file: Path):
        return super().from_file(file, SpeciesLine)


class Network(BaseModel):
    gas_reactions: Reaction
    gas_species: Species
    grain_reactions: Reaction
    grain_species: Species
    element: Elements

    @classmethod
    def from_dir(cls, d: Path) -> Self:
        nf = NetworkFiles.from_dir(d)

        fields = {}

        # Loop over each attribute of the model.
        for attribute, field_info in cls.model_fields.items():
            field_type = field_info.annotation  # Type of the attribute

            fields[attribute] = field_type.from_file(
                nf.__getattribute__(attribute))

        return cls(**fields)

    @property
    def nb_species(self) -> int:
        return self.gas_species.nb_lines + self.grain_species.nb_lines

    @property
    def nb_reactions(self) -> int:
        return self.gas_reactions.nb_lines + self.grain_reactions.nb_lines


class NetworkFiles(BaseModel):
    gas_reactions: Path
    gas_species: Path
    grain_reactions: Path
    grain_species: Path
    element: Path

    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        map = {attribute: d / f'{attribute}.in'
               for attribute in cls.model_fields.keys()}

        for file in map.values():
            if not file.is_file():
                raise FileNotFoundError(f'{file}')

        return cls(**map)
