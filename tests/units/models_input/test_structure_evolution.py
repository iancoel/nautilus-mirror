from pathlib import Path

from nautilus_scripts import StructureEvolution


def test_structure_evolution(simu_dir: Path):
    s = StructureEvolution.from_dir(simu_dir)
