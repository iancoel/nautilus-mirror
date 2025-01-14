import tempfile
from pathlib import Path

from nautilus_scripts import Parameter


def test_parameter_model(simu_dir: Path):
    """Test that loading the model from file and dumping it work"""
    p = Parameter.from_dir(simu_dir)

    with tempfile.TemporaryFile(mode='w') as fp:
        p.dump(fp)


def test_parameter_model_reload(simu_dir: Path):
    """Read parameters, and reload its dump."""
    p = Parameter.from_dir(simu_dir)

    with tempfile.NamedTemporaryFile(mode='w') as f:
        p.dump(f)
        f.flush()  # Flush content

        q = Parameter.from_file(Path(f.name))

    assert p == q
