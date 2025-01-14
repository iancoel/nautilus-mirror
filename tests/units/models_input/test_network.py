from pathlib import Path

import pytest

from nautilus_scripts import Network
from nautilus_scripts.serial.input.network.models import NetworkFiles, Reaction, Species


@pytest.fixture
def nf(simu_dir: Path) -> NetworkFiles:
    return NetworkFiles.from_dir(simu_dir)


def test_network_file_model(nf: NetworkFiles):
    assert nf.gas_reactions.is_file()
    assert nf.gas_species.is_file()

    assert nf.grain_reactions.is_file()
    assert nf.grain_species.is_file()


def test_reaction_gas(nf: NetworkFiles):
    r = Reaction.from_file(nf.gas_reactions)


def test_reaction_grain(nf: NetworkFiles):
    r = Reaction.from_file(nf.grain_reactions)


def test_species_gas(nf: NetworkFiles):
    r = Species.from_file(nf.gas_species)


def test_species_grain(nf: NetworkFiles):
    r = Species.from_file(nf.grain_species)


def test_network(simu_dir: Path):
    n = Network.from_dir(simu_dir)
