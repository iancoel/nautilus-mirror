from pathlib import Path

from nautilus_scripts import Static1D


def test_static_1D(simu_dir: Path):
    s = Static1D.from_dir(simu_dir)
