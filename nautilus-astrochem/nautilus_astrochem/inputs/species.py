"""
Allows to represent a species, splitting the phase key from the species formula.

This allows to validate through `pyvalem` the species by using `pyvalem.Formula`.

"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Literal, override

from pyvalem.formula import Formula  # pyright: ignore [reportMissingTypeStubs]


@dataclass
class GasSpecies:
    """Gas species."""

    _species: str
    formula: Formula

    def as_str(self) -> str:
        return f'{self._species}'

    @override
    def __str__(self) -> str:
        return self.as_str()


@dataclass
class XSpecies:
    """X species."""

    _species: str
    formula: Formula

    def as_str(self) -> str:
        return f'X{self._species}'

    @override
    def __str__(self) -> str:
        return self.as_str()


@dataclass
class JSpecies:
    """Surface species."""

    _species: str
    formula: Formula

    def as_str(self) -> str:
        return f'J{self._species}'

    @override
    def __str__(self) -> str:
        return self.as_str()


@dataclass
class KSpecies:
    """Mantle species."""

    _species: str
    formula: Formula

    def as_str(self) -> str:
        return f'K{self._species}'

    @override
    def __str__(self) -> str:
        return self.as_str()


GrainType = Literal['GRAIN0', 'GRAIN-']


@dataclass
class GrainSpecies:
    """Store `GRAIN0` or `GRAIN-` state"""

    value: GrainType

    def as_str(self) -> str:
        return f'{self.value}'

    @override
    def __str__(self) -> str:
        return self.as_str()


SpeciesLike = GasSpecies | XSpecies | JSpecies | KSpecies | GrainSpecies


class Species:
    """
    Factory to parse a species as a str and return the proper species kind while also validating the formula.
    Calling Species( <H2O> or <JH2O> or <KH2O> ) should return the proper species class"""

    def __new__(cls, name: str) -> SpeciesLike:
        # Exit early for grains.
        if name in ('GRAIN0', 'GRAIN-'):  # ruff: ignore[literal-membership]
            return GrainSpecies(name)

        if name.startswith('J'):
            class_type = JSpecies
            name = name[1:]
        elif name.startswith('K'):
            class_type = KSpecies
            name = name[1:]
        elif name.startswith('X'):
            class_type = XSpecies
            name = name[1:]
        else:
            class_type = GasSpecies

        formula = Formula(name)
        return class_type(name, formula)
