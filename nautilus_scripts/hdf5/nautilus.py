from pathlib import Path
from collections.abc import Mapping

import astropy.units as u
import h5py as h5
import numpy as np
from h5py import Dataset

from .dataset import create_dataset
from .index import create_index
from .utils import Parameter


def create_parameters(nb_species: int, nb_reactions: int, nb_spatial: int, nb_outputs: int) -> Mapping[str, Parameter]:
    # Create parameters of the outputs of a nautilus simulation.
    time = Parameter.from_shape(name='time', shape=(nb_outputs,), dtype=float, units=u.s, short_name='t',
                                default=np.nan)
    spatial = Parameter.from_shape(name='spatial', shape=(nb_spatial,), dtype=float, units=u.AU, short_name='X',
                                   default=-1)

    species = Parameter.from_shape(name='species', shape=(nb_species,), dtype=str, units=u.dimensionless_unscaled,
                                   short_name='Species', dtype_hdf5=h5.string_dtype())

    # Parameters with hardcoded values.
    reactions = Parameter(name='reactions', value=np.array(range(nb_reactions)), dtype_hdf5=int,
                          units=u.dimensionless_unscaled, short_name='Reactions')

    mol_column_density_values = np.asarray(
        ['H_column_density', 'H2_column_density', 'CO_column_density', 'N2_column_density'])
    mol_column_density = Parameter(name='mol_column_density',
                                   value=mol_column_density_values,
                                   units=u.dimensionless_unscaled,
                                   short_name='MCD', dtype_hdf5=h5.string_dtype())

    return {'time': time,
            'spatial': spatial,
            'species': species,
            'reactions': reactions,
            'mol_column_density': mol_column_density}


def create_empty_nautilus_hdf5(file: Path, **parameters: Parameter):
    """Create a file matching the structure of the outputs of nautilus.
        `parameters` should define a `Parameter` for 'time', 'spatial', 'species', 'reactions', 'column_densities'.
    """

    with h5.File(file, 'w') as h5f:
        # Create the indexes for the scales.
        indexes_grid: Mapping[str, Dataset] = {name: create_index(h5f, parameter=parameter, fill=False)
                                               for name, parameter in parameters.items()}

        # Create variables
        rates = create_dataset(h5f, name='rates', dtype=float, unit=u.dimensionless_unscaled,
                               dims=('time', 'spatial', 'reactions'), indexes=indexes_grid,
                               chunks=(1, indexes_grid['spatial'].size, indexes_grid['reactions'].size))

        abundances = create_dataset(h5f, name='abundances', dtype=float, unit=u.dimensionless_unscaled,
                                    dims=('time', 'spatial', 'species',), indexes=indexes_grid,
                                    chunks=(1, indexes_grid['spatial'].size, indexes_grid['species'].size))

        gas_temperature = create_dataset(h5f, name='gas_temperature', dtype=float, unit=u.Unit('K'),
                                         dims=('time', 'spatial'), indexes=indexes_grid,
                                         chunks=(1, indexes_grid['spatial'].size))
        dust_temperature = create_dataset(h5f, name='dust_temperature', dtype=float, unit=u.Unit('K'),
                                          dims=('time', 'spatial'), indexes=indexes_grid,
                                          chunks=(1, indexes_grid['spatial'].size))
        H_number_density = create_dataset(h5f, name='H_number_density', dtype=float, unit=u.Unit('1/cm^3'),  # part/cm3
                                          dims=('time', 'spatial'), indexes=indexes_grid,
                                          chunks=(1, indexes_grid['spatial'].size))
        visual_extinction = create_dataset(h5f, name='visual_extinction', dtype=float, unit=u.Unit('mag'),
                                           dims=('time', 'spatial'), indexes=indexes_grid,
                                           chunks=(1, indexes_grid['spatial'].size))
        CR_IONISATION_RATE_1D = create_dataset(h5f, name='CR_IONISATION_RATE_1D', dtype=float, unit=u.Unit('s-1'),
                                               dims=('time', 'spatial'), indexes=indexes_grid,
                                               chunks=(1, indexes_grid['spatial'].size))

        col_dens = create_dataset(h5f, name='col_dens', dtype=float, unit=u.Unit('cm-2'),
                                  dims=('time', 'spatial', 'mol_column_density'), indexes=indexes_grid,
                                  chunks=(1, indexes_grid['spatial'].size, indexes_grid['mol_column_density'].size))
