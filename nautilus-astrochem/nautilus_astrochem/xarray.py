from __future__ import annotations

from typing import TYPE_CHECKING, Literal, overload

import numpy as np
import xarray as xr
from xarray import DataArray, Dataset, DataTree

if TYPE_CHECKING:
    from xarray.core.groupby import DataArrayGroupBy, DatasetGroupBy


type PhaseType = Literal['gas', 'surface', 'mantle', 'grain', 'X']
type ReactionKind = Literal['destruction', 'production']


def convert_to_proper_units[D: (Dataset | DataArray)](d: D) -> D:
    """Convert time and spatial units to proper units."""
    import pint_xarray  # pyright: ignore[reportUnusedImport]  # ruff: ignore[unused-import]

    if 'time' in d.dims:
        time = d['time'].pint.quantify().pint.to('yr')
        d = d.assign_coords(time=time)

    if 'spatial' in d.dims:
        spatial = d['spatial'].pint.quantify().pint.to('au')
        d = d.assign_coords(spatial=spatial)

    return d


def sel_species_by_phase[T: (DataArray | Dataset)](d: T, phase: PhaseType) -> T:
    """Allow to perform a selection over a specific phase"""
    match phase:
        case 'surface':
            return d.sel(species=d.species.str.startswith('J'))
        case 'mantle':
            return d.sel(species=d.species.str.startswith('K'))
        case 'grain':
            return d.sel(species=d.species.str.startswith('GRAIN'))
        case 'X':
            return d.sel(species=d.species.str.startswith('X'))
        case 'gas':
            pass

    filters = np.logical_or.reduce([
        d.species.str.startswith('J'),
        d.species.str.startswith('K'),
        d.species.str.startswith('GRAIN'),
        d.species.str.startswith('X'),
    ])

    return d.sel(species=np.logical_not(filters))


@overload
def group_by_species_phase(d: Dataset) -> DatasetGroupBy: ...
@overload
def group_by_species_phase(d: DataArray) -> DataArrayGroupBy: ...


def group_by_species_phase(d: (DataArray | Dataset)) -> DataArrayGroupBy | DatasetGroupBy:
    """Group species by phase."""

    species: DataArray = d.species

    phase = xr.DataArray(
        np.select(
            condlist=[
                species.str.startswith('GRAIN'),
                species.str.startswith('X'),
                species.str.startswith('J'),
                species.str.startswith('K'),
            ],
            choicelist=['grain', 'X', 'surface', 'mantle'],
            default='gas',
        ),
        dims='species',
        name='phase',
    )

    return d.groupby(phase)


def read_csr_matrix(d: Dataset, kind: ReactionKind, species: str) -> DataArray:
    # Get index of the species
    species_idx = d['species'].get_index('species').get_indexer([species])
    species_id = int(species_idx[0]) + 1

    # Get the slice
    indptr = d[f'{kind}_cumsum_reactions_per_species']
    sl = slice(*tuple(map(int, indptr.isel(species_indptr=[species_id - 1, species_id]))))

    arg_rename = {f'{kind}_reactions': 'reactions'}
    # Get the non-zere reactions indices
    indices = d[f'{kind}_reactions_per_species'][sl].rename(**arg_rename) - 1

    data = d[f'{kind}_rates'][sl].rename(**arg_rename).assign_coords(reactions=d['reactions'].isel(reactions=indices))

    return data.expand_dims({'species': d['species'].isel(species=species_idx)}, axis=0)


def get_species_rate(
    d: DataTree, kind: ReactionKind, species: str, *, n: int, percent: bool, no_swapping: bool
) -> DataArray:
    """Get reaction rates for a species, select using `max`"""

    # Get rates of the reactions matching the species.
    rates = read_csr_matrix(d['rates'], kind, species)  # pyright: ignore[reportArgumentType]

    # Drop surface/mantle swapping reactions (JX -> KX, type 40; KX -> JX, type 41).
    if no_swapping is True:
        reaction_type = d['network'].reaction_type.sel(reactions=rates.reactions)
        rates = rates.sel(reactions=~reaction_type.isin([40, 41]))

    # Sort rates to get the order of the reactions.
    reactions = rates.reactions.sortby(rates.max(['species', 'time', 'spatial'])).tail(reactions=n)[::-1]

    if percent is True:
        # Make percentages.
        rates = (100 * rates.squeeze('species') / rates.squeeze('species').sum('reactions')).expand_dims('species')

    return rates.sel(reactions=reactions)
