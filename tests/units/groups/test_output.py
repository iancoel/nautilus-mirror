from pathlib import Path

from nautilus_scripts import Output


def test_output(simu_dir: Path):
    s = Output.from_dir(simu_dir)
