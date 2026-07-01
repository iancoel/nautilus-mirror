from __future__ import annotations

from typing import TYPE_CHECKING, Literal

from xarray import DataArray, Dataset, DataTree

if TYPE_CHECKING:
    from xarray.plot import FacetGrid

type Kind = Literal['destruction', 'production']


def enable_grid(fg: FacetGrid, alpha: float = 0.3) -> None:
    for ax in fg.axs.flat:
        ax.grid(visible=True, alpha=alpha)


def convert_to_proper_units[D: (Dataset | DataArray)](d: D) -> D:
    """Convert time and spatial units to proper units."""
    time = d['time'].pint.quantify().pint.to('yr')
    spatial = d['spatial'].pint.quantify().pint.to('au')

    return d.assign_coords(time=time, spatial=spatial)


def select_time[D: (Dataset | DataArray)](
    d: D, t: int | list[int] | None, tmin: int | None = None, tmax: int | None = None
) -> D:
    if t is not None:
        d = d.isel(time=to_list(t))

    time = d['time']
    if tmin is not None:
        d = d.where(time >= time.isel(time=tmin))

    if tmax is not None:
        d = d.where(time <= time.isel(time=tmax))

    return d


def select_spatial[D: (DataTree | Dataset | DataArray)](d: D, x: int | list[int] | None) -> D:
    if x is None:
        return d

    return d.isel(spatial=to_list(x))


def select_species[D: (DataTree | Dataset | DataArray)](d: D, species: str | list[str]) -> D:
    return d.sel(species=to_list(species))


def select_elemental_species[D: (DataTree | Dataset | DataArray)](d: D, elemental_species: str | list[str]) -> D:
    return d.sel(elemental_species=to_list(elemental_species))


def read_csr_matrix(d: Dataset, kind: Kind, species: str) -> DataArray:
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


def get_species_rate(d: DataTree, kind: Kind, species: str, n: int, *, percent: bool) -> DataArray:
    """Get reaction rates for a species, select using `max`"""

    # Get rates of the reactions matching the species.
    rates = read_csr_matrix(d['rates'], kind, species)  # pyright: ignore[reportArgumentType]

    # Sort rates to get the order of the reactions.
    reactions = rates.reactions.sortby(rates.max(['species', 'time', 'spatial'])).tail(reactions=n)[::-1]

    if percent is True:
        # Make percentages.
        rates = (100 * rates.squeeze('species') / rates.squeeze('species').sum('reactions')).expand_dims('species')

    return rates.sel(reactions=reactions)


def enable_pint_matplotlib_support():
    from pint_xarray import unit_registry as ureg

    ureg.setup_matplotlib(enable=False)


def to_list[T](x: T | list[T]) -> list[T]:
    return x if isinstance(x, list) else [x]
