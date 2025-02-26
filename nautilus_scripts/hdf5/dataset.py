from typing import Type
from collections.abc import Mapping

import astropy.units as u
from h5py import Dataset, Group

from .scale import attach_scales


def create_dataset(g: Group, *, name: str, dtype: type, unit: u.UnitBase,
                   dims: tuple[str, ...], indexes: Mapping[str, Dataset],
                   **kwargs) -> Dataset:
    """Create a dataset from its dimension scales.
    """
    dims = [indexes[dim] for dim in dims]

    shape = sum([d.shape for d in dims], ())

    ds = g.create_dataset(name=name, shape=shape, dtype=dtype, **kwargs)

    # Add units
    ds.attrs['units'] = unit.to_string()

    # Attach scales
    attach_scales(ds, *dims)

    return ds
