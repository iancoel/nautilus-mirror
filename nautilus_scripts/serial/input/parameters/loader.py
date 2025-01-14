from pathlib import Path

from ..._utils.io import read_fortran_lines


def read_parameters_file(file: Path) -> dict[str, str]:
    """Read a `paramters.in` and extract the parameters from it."""
    parameters = {}

    # Read parameters to a dict.
    with open(file, 'r') as file:
        for line in read_fortran_lines(file):

            if '=' not in line:
                raise ValueError('Invalid line.')

            key, value = line.split('=', 1)
            parameters[key.strip()] = value.strip()

    return parameters
