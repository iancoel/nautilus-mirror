from pathlib import Path

from nautilus_scripts import ElementalAbundances


def test_elemental_abundances(simu_dir: Path):
    e = ElementalAbundances.from_dir(simu_dir)
