from __future__ import annotations

from dataclasses import dataclass
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from collections.abc import Iterator
    from pathlib import Path


@dataclass
class NautilusNetwork:
    """Represent a nautilus network.

    We assume that all network file are stored in a common directory.
    Moreover, the name of each file is not customizable.
    """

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

    @property
    def files(self) -> Iterator[Path]:
        """Iterate over all files in the network."""
        yield self.gas_species
        yield self.grain_species

        yield self.gas_reactions
        yield self.grain_reactions

        yield self.surface_parameters
        yield self.activation_energies_refs

    @property
    def exists(self) -> bool:
        """Check if all network file exists."""
        return all(p.exists() for p in self.files)
