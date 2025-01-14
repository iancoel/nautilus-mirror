import argparse
import warnings
from pathlib import Path

import astropy.units as u
import h5py as h5
import numpy as np
from scipy.io import FortranFile

from nautilus_scripts import Input
from nautilus_scripts.hdf5 import nautilus


def read_species_out(file: Path) -> list[str]:
    """Helper to retrieve the name of the species."""
    import re

    with open(file, "r") as file:
        lines = file.readlines()
    molecule_names = []

    # Regular expression to match words (molecule names) and ignore the numeric prefixes like '1)', '2)', etc.
    for line in lines:
        # Remove numeric prefixes like "1)", "2)" etc.
        clean_line = re.sub(r"\d+\)", "", line).strip()

        molecules_in_line = clean_line.split()
        molecule_names.extend(molecules_in_line)

    return molecule_names


def consolidate_simulation(simu_path: Path, file: Path):
    """This creates a hdf5 file representing a simulation output structure."""
    input = Input.from_dir(simu_path)

    # Create the parameters that will be used as dimensions for the variables.
    parameters = nautilus.create_parameters(
        nb_species=input.network.nb_species,
        nb_reactions=input.network.nb_reactions,
        nb_spatial=input.parameter.spatial_resolution,
        nb_outputs=input.parameter.output_parameter.nb_outputs,
    )

    # Use the previous parameters to create the file, without filing either the indexes or the variable
    nautilus.create_empty_nautilus_hdf5(file, **parameters)


def fill_simulation_from_ps(simu_path: Path, file: Path):
    """Fill a hdf5 file with the output of `nautilus_outputs`, not able to fully fill the datasets."""
    warnings.warn("This mode is not fully implemented!")
    warnings.warn("Not all datasets can be filled, due to missing data!")

    struct_dir = simu_path / "struct"
    ab_dir = simu_path / "ab"

    assert not (struct_dir / "isort.output.00002.struct").exists()

    species = [ab.stem for ab in ab_dir.glob("*.ab")]

    with h5.File(file, "r+") as f:
        # Indexes to fill
        # spatial = f['spatial']
        # reactions = f['reactions']

        # Variables to fill
        rates = f["rates"]
        col_dens = f["col_dens"]

        f["species"][:] = species

        table = np.loadtxt(struct_dir / "output.00001.struct", skiprows=2)
        assert table.shape[:-1] == f["time"].shape
        f["time"][:] = table[:, 0]

        f["gas_temperature"][:, 0] = table[:, 1]
        f["dust_temperature"][:, 0] = table[:, 2]
        f["H_number_density"][:, 0] = table[:, 3]
        f["visual_extinction"][:, 0] = table[:, 4]
        f["CR_IONISATION_RATE_1D"][:, 0] = table[:, 5]

        for mol_idx, mol in enumerate(species):
            table = np.loadtxt(ab_dir / f"{mol}.ab", skiprows=1)
            assert table.shape == f["time"].shape + (2,)

            spatial_idx = 0

            f["abundances"][:, spatial_idx, mol_idx] = table[:, 1]


def fill_simulation(simu_path: Path, file: Path):
    """Fill a hdf5 file with the output of the simulation."""
    with h5.File(file, "r+") as f:
        # Indexes to fill
        species = f["species"]
        time = f["time"]
        spatial = f["spatial"]
        reactions = f["reactions"]

        # Variables to fill
        rates = f["rates"]
        abundances = f["abundances"]
        gas_temperature = f["gas_temperature"]
        dust_temperature = f["dust_temperature"]
        H_number_density = f["H_number_density"]
        visual_extinction = f["visual_extinction"]
        CR_IONISATION_RATE_1D = f["CR_IONISATION_RATE_1D"]
        col_dens = f["col_dens"]

        # Fill the species
        species[:] = read_species_out(simu_path / "species.out")

        # Get the name of the files for each timestep
        abundance_files: list[Path] = [
            simu_path / f"abundances.{i + 1:06}.out" for i in range(time.size)
        ]
        rates_files: list[Path] = [
            simu_path / f"rates.{i + 1:06}.out" for i in range(time.size)
        ]
        col_dens_files: list[Path] = [
            simu_path / f"col_dens.{i + 1:06}.out" for i in range(time.size)
        ]
        static_dat_file: Path = Path(simu_path) / "1D_static.dat"

        ns = len(spatial)
        reactions[:] = np.asarray(range(len(reactions)))

        if ns > 1:
            data = np.loadtxt(static_dat_file, skiprows=1)
            spatial[:] = data[:, 0] * u.AU

        # Read `abundances.XXXXXX.out`
        for i, file in enumerate(abundance_files):
            with FortranFile(file) as src:
                time[i] = src.read_reals()[0]

                tmp = src.read_reals().reshape(
                    5, ns
                )  # this should read 5 block of reals.

                gas_temperature[i, :] = tmp[0, :]
                dust_temperature[i, :] = tmp[1, :]
                H_number_density[i, :] = tmp[2, :]
                visual_extinction[i, :] = tmp[3, :]
                CR_IONISATION_RATE_1D[i, :] = tmp[4, :]

                abundances[i] = src.read_reals().reshape(abundances[i].shape)

        # Read `rates.XXXXXX.out`
        for i, file in enumerate(rates_files):
            with FortranFile(file) as src:
                rates[i] = src.read_reals().reshape(rates[i].shape)

        # Read `col_dens.XXXXXX.out`
        for i, file in enumerate(col_dens_files):
            data = np.loadtxt(file, skiprows=1)
            col_dens[i] = data


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument("filename", type=Path, help="Name for the hdf5 file.")

    parser.add_argument("input", type=Path, help="Simulation directory.")

    parser.add_argument("--empty", action="store_true", help="Only create structure.")

    parser.add_argument(
        "--ab",
        action="store_true",
        help="Read of data from input and `nautilus_ouptuts` only.",
    )

    args = parser.parse_args()

    input_path: Path = args.input
    filename: Path = args.filename
    empty: bool = args.empty

    if not input_path.is_dir():
        raise NotADirectoryError

    if filename.is_dir():
        raise IsADirectoryError

    consolidate_simulation(input_path, filename)

    if empty is False:
        fill_simulation(input_path, filename)


if __name__ == "__main__":
    main()
