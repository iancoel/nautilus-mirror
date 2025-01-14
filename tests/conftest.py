from pathlib import Path

import pytest


@pytest.fixture
def simu_dir() -> Path:
    return Path('example_simulation')
