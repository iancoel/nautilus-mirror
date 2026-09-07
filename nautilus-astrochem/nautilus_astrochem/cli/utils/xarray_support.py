from __future__ import annotations

from typing import TYPE_CHECKING

from xarray import DataArray, Dataset, DataTree

if TYPE_CHECKING:
    from xarray.plot import FacetGrid


def enable_grid(fg: FacetGrid, alpha: float = 0.3) -> None:
    for ax in fg.axs.flat:
        ax.grid(visible=True, alpha=alpha)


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


def enable_pint_matplotlib_support():
    from pint_xarray import unit_registry as ureg

    ureg.setup_matplotlib(enable=False)


def to_list[T](x: T | list[T]) -> list[T]:
    return x if isinstance(x, list) else [x]
