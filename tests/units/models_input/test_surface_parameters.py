from pathlib import Path

from nautilus_scripts import SurfaceParameters


def test_surface_parameters(simu_dir: Path):
    s = SurfaceParameters.from_dir(simu_dir)
