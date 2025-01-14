from pathlib import Path

from nautilus_scripts.serial._config import NB_PRIME_ELEMENTS
from nautilus_scripts.serial.input.network.element import Elements


def test_elements(simu_dir: Path):
    e = Elements.from_dir(simu_dir)

    assert len(e.items) == NB_PRIME_ELEMENTS
