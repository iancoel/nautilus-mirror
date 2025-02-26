from dataclasses import dataclass
from typing import Type

import astropy.units as u
import numpy as np


@dataclass
class Parameter:
    """This class represents an indexes."""
    name: str  # Name of the parameter
    value: np.ndarray  # Value taken by the parameter
    units: u.UnitBase  # Units of the parameter
    short_name: str | None = None  # Used to generate filename

    dtype_hdf5: type | None = None

    @classmethod
    def from_shape(cls, name: str, shape: tuple[int, ...], dtype: type, units: u.UnitBase,
                   short_name: str | None = None, dtype_hdf5: type | None = None, default=None):
        assert len(shape) == 1, 'Should be 1 dimensional!'

        value = np.empty(shape=shape, dtype=dtype)

        if default is not None:
            value.fill(default)

        return cls(name=name,
                   value=value,
                   units=units, short_name=short_name,
                   dtype_hdf5=dtype_hdf5)

    @property
    def shape(self) -> tuple[int]:
        return (self.size,)

    @property
    def size(self) -> int:
        return self.value.size

    @property
    def dtype(self) -> type:
        return self.dtype_hdf5 or self.value.dtype
