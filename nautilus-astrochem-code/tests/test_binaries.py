import pytest
from nautilus_astrochem_code.binaries.binary import get_nautilus_binary


@pytest.mark.parametrize('binary_name', ['nautilus_code', 'nautilus_rates_netcdf'])
def test_binaries(binary_name):
    """Ensure that the binaries are available."""

    with get_nautilus_binary(binary_name) as binary:
        assert binary.exists() and binary.is_file()
