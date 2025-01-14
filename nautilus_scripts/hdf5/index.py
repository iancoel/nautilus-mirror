import astropy.units as u
from h5py import Dataset, Group

from .utils import Parameter


# - `Dataset` <=> `Parameter`
# Create an index from a `Parameter`.
def create_index(g: Group, *, parameter: Parameter, fill: bool = True) -> Dataset:
    # Create the dataset for an index.
    ds: Dataset = g.create_dataset(parameter.name, shape=parameter.shape, dtype=parameter.dtype)

    # ds.attrs['short_name'] = parameter.short_name

    if parameter.units is not None:
        ds.attrs['units'] = parameter.units.to_string()
    else:
        ds.attrs['units'] = u.dimensionless_unscaled.to_string()

    # Make it a scale
    ds.make_scale(ds.name)

    if fill is True:
        ds[:] = parameter.value

    return ds


# From an index, create a parameter.
def index_to_parameter(ds: Dataset) -> Parameter:
    """From an index in a hdf5 file, return a `Parameter` object describing it."""

    # Make the units valid
    units = ds.attrs['units']
    if units in ('', '?'):
        units = u.dimensionless_unscaled.to_string()

    return Parameter(name=ds.name[1:],
                     value=ds[:],
                     units=u.Unit(units), )
