from pathlib import Path

from nautilus_scripts import Abundances


def test_abundances(simu_dir: Path):
    e = Abundances.from_dir(simu_dir)
