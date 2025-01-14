from pathlib import Path

from nautilus_scripts import Input


def test_input(simu_dir: Path):
    s = Input.from_dir(simu_dir)
