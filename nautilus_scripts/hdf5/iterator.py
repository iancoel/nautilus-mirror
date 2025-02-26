from itertools import product
from collections.abc import Iterator

from h5py import Dataset, Group


def enumerated_product(*args):
    """This allows to iterate over a product while also enumerating with an index."""
    yield from zip(product(*(range(len(x)) for x in args)), product(*args))


# Allow to iterate over datasets. Allow to select a specific kind of datasets.
def iterate_datasets(g: Group) -> Iterator[Dataset]:
    for ds in g.values():
        if not isinstance(ds, Dataset):
            continue

        yield ds


def iterate_indexes(g: Group) -> Iterator[Dataset]:
    ds: Dataset
    for ds in iterate_datasets(g):
        if 'CLASS' in ds.attrs and ds.attrs['CLASS'] == b'DIMENSION_SCALE':
            yield ds


def iterate_scaled_data(g: Group) -> Iterator[Dataset]:
    for ds in iterate_datasets(g):
        if 'DIMENSION_LABELS' in ds.attrs:
            yield ds
