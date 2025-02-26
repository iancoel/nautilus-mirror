from pathlib import Path
from collections.abc import Mapping

import astropy.units as u
import h5py as h5
import numpy as np
from h5py import Dataset

from nautilus_scripts.hdf5 import create_index, index_to_parameter
from nautilus_scripts.hdf5.iterator import iterate_indexes, iterate_scaled_data

from .grid import Grid


def create_grid_file(filename: Path, grid: Grid):
    """Create the hdf5 file unifying the outputs of the grid"""

    # Create the file representing the outputs from a gridded computation
    with h5.File(filename, 'w') as f:
        filename_of_a_simulation: Path = next(grid.walk())[1]

        # Create indexes for the grid parameters. Store the results in a mapping name -> Dataset
        indexes_grid: Mapping[str, Dataset] = {parameter.name: create_index(f, parameter=parameter)
                                               for parameter in grid.parameters()}

        # Now, we extract information from a simulation.
        # Create indexes for the outputs parameters. Store the results in a mapping name -> Dataset
        with h5.File(filename_of_a_simulation) as simu:
            indexes_params: Mapping[str, Dataset] = {index.name: create_index(f, parameter=index_to_parameter(index))
                                                     for index in iterate_indexes(simu)}

            # For each dataset containing data, prepare the virtual storage
            for ds in iterate_scaled_data(simu):
                layout = h5.VirtualLayout(shape=grid.shape + ds.shape, dtype=ds.dtype)
                # Fill the layout
                for idx, file_slice in grid.walk():
                    vsource = h5.VirtualSource(file_slice, name=ds.name, shape=ds.shape)
                    layout[idx] = vsource

                vds = f.create_virtual_dataset(ds.name, layout=layout, fillvalue=np.nan)
                vds.attrs['units'] = ds.attrs.get('units', u.dimensionless_unscaled.to_string())
                # Now, attach the proper scale:

                # Apply dimensions from the grid, ie the first ones
                for d, (key, scale_ds) in enumerate(indexes_grid.items()):
                    vds.dims[d].label = grid.parameter(key).name
                    vds.dims[d].attach_scale(scale_ds)

                # Fetch dimensions from the slices.
                for d, es in enumerate(ds.dims):
                    for label, ds_dim in es.items():
                        scale_name: str = ds_dim.name
                        scale_ds: Dataset = f[scale_name]

                        # BUG: Mettre un label

                        vds.dims[d + len(grid.shape)].attach_scale(scale_ds)
