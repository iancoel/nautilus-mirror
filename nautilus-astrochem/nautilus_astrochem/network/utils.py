from __future__ import annotations

from dataclasses import dataclass
from typing import TYPE_CHECKING, Self

if TYPE_CHECKING:
    from pathlib import Path


@dataclass
class NautilusNetwork:
    """Represent a nautilus network."""

    name: str
    """Name of the network."""
    path: Path
    """Path to the network directory."""

    @property
    def gas_species(self) -> Path:
        return self.path / 'gas_species.in'

    @property
    def grain_species(self) -> Path:
        return self.path / 'grain_species.in'

    @property
    def gas_reactions(self) -> Path:
        return self.path / 'gas_reactions.in'

    @property
    def grain_reactions(self) -> Path:
        return self.path / 'grain_reactions.in'

    @property
    def surface_parameters(self) -> Path:
        return self.path / 'surface_parameters.in'

    @property
    def activation_energies_refs(self) -> Path:
        return self.path / 'activation_energies_refs.in'

    @classmethod
    def from_path(cls, name: str, path: Path) -> Self:
        return cls(name=name, path=path)
