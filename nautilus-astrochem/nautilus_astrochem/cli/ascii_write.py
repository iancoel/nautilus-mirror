from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING, Annotated

import tyro
import xarray as xr
from loguru import logger
from nautilus_astrochem_code.binaries.utils import check_output_file_exists
from tqdm import tqdm
from tyro.extras import SubcommandApp

from nautilus_astrochem.xarray import convert_to_proper_units

from .utils.xarray_support import select_species

if TYPE_CHECKING:
    from xarray.core.dataarray import DataArray
    from xarray.core.dataset import Dataset

app_ascii_write = SubcommandApp()


@app_ascii_write.command
def abundances(p: Annotated[NautilusWriteAbundances, tyro.conf.arg(name='')]) -> None:
    """Write the abundances as ascii."""

    p.load_env()
    logger.debug(p)

    check_output_file_exists(p.filename)

    # Create output directory
    p.output.mkdir(exist_ok=True, parents=True)

    # Load file content
    with xr.open_dataset(p.filename) as ds:
        da = ds['abundances']

        if p.species is not None:
            da = select_species(da, p.species)

        da = convert_to_proper_units(da).load()

    for species in (pbar := tqdm(da.species.values)):
        pbar.set_postfix_str(species)
        write_abundances(da.sel(species=species), p.output / f'{species}.ab')


@app_ascii_write.command
def abundances_initial(p: Annotated[NautilusWriteAbundancesInitial, tyro.conf.arg(name='')]):
    """Write the abundances form an output file so that they can be used as an `abundances.in`."""
    from nautilus_astrochem.inputs.abundances import generate_abundances_content

    p.load_env()
    logger.debug(p)

    check_output_file_exists(p.filename)

    # Load file content
    with xr.open_dataset(p.filename) as ds:
        da = ds['abundances'].isel(time=p.time, spatial=p.spatial, drop=True)

        da = convert_to_proper_units(da).load()

    logger.debug(da)

    with p.output.open('w') as f:
        f.writelines(generate_abundances_content(da.to_series().items()))  # pyright: ignore[reportArgumentType]


@app_ascii_write.command
def col_dens(p: Annotated[NautilusWriteColDens, tyro.conf.arg(name='')]) -> None:
    """Write the column density as ascii."""

    p.load_env()
    logger.debug(p)

    check_output_file_exists(p.filename)

    # Create output directory
    p.output.mkdir(exist_ok=True, parents=True)

    # Load file content
    with xr.open_datatree(p.filename) as dt:
        ds = dt['physical-parameters'].to_dataset()['col_dens']
        ds = convert_to_proper_units(ds).load()

    for i, _ in tqdm(enumerate(ds.spatial.values)):
        write_col_dens(ds.isel(spatial=i), p.output / f'col_dens.{i + 1:06d}.out')


@app_ascii_write.command
def rates(p: Annotated[NautilusWriteRates, tyro.conf.arg(name='')]) -> None:
    """Write the rate coefficients and the rates as ascii"""

    p.load_env()
    logger.debug(p)

    check_output_file_exists(p.filename)

    # Create output directory
    p.output.mkdir(exist_ok=True, parents=True)

    # Load file content
    dt = xr.open_datatree(p.filename)

    # Load the network
    network = dt['network'].to_dataset()

    reaction_lines = get_reactions_as_str(network, extend_species_for_reactions(dt.species))
    reaction_id = network['reaction_id'].load()
    reaction_type = network['reaction_type'].load()

    rate_coeffs: DataArray = dt['rate_coeffs'].load()  # pyright: ignore[reportAssignmentType]
    rates: DataArray = dt['rates']['reaction_rates'].load()  # pyright: ignore[reportAssignmentType]

    for i, _ in tqdm(enumerate(dt.spatial.values)):
        write_rates(
            rate_coeffs.isel(spatial=i),
            rates.isel(spatial=i),
            reaction_lines,
            reaction_id,
            reaction_type,
            p.output / f'rate_coefficients.{i + 1:06d}.out',
            p.output / f'rates.{i + 1:06d}.out',
        )


@app_ascii_write.command
def major_reactions(p: Annotated[NautilusWriteMajorReactions, tyro.conf.arg(name='')]) -> None:
    """Show the major reactions for a given species."""
    p.load_env()
    logger.debug(p)


@app_ascii_write.command
def struct(p: Annotated[NautilusWriteStruct, tyro.conf.arg(name='')]) -> None:
    """Write the struct as ascii"""

    p.load_env()
    logger.debug(p)

    check_output_file_exists(p.filename)

    # Create output directory
    p.output.mkdir(exist_ok=True, parents=True)

    # Load file content
    with xr.open_datatree(p.filename) as dt:
        ds = dt['physical-parameters'].to_dataset()
        ds = convert_to_proper_units(ds)

        for i, _ in tqdm(enumerate(ds.spatial.values)):
            write_struct(ds.isel(spatial=i), p.output / f'output.{i + 1:06d}.struct')


@dataclass
class NautilusWriteAbundances:
    species: str | list[str] | None = None
    """Select species to export, if `None` all species are exported"""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('ab')
    """Directory where to write the per species file"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)


@dataclass
class NautilusWriteAbundancesInitial:
    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('abundances.tmp')
    """Name of the file to write the abundances like `abundances.in`."""

    time: Annotated[int, tyro.conf.arg(aliases=['-t'])] = -1
    """Index of the desired time"""
    spatial: Annotated[int, tyro.conf.arg(aliases=['-s'])] = -1
    """Index of the desired spatial point"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)


@dataclass
class NautilusWriteColDens:
    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('col_dens')
    """Directory where to write the file"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)


@dataclass
class NautilusWriteRates:
    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('rates')
    """Directory where to write the file"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)


@dataclass
class NautilusWriteMajorReactions:
    species: str | list[str] | None = None
    """Select species to export, if `None` all species are exported"""

    percent: bool = True
    """Show rates in percent."""

    top: int | bool = 10
    """Show only the top `top` reactions. If `False` all reactions are shown."""

    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('major_reactions')
    """Directory where to write the file"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)


@dataclass
class NautilusWriteStruct:
    filename: Annotated[Path, tyro.conf.arg(aliases=['-f'])] = Path('output.nc')
    """Optional path of the netCDF input file"""

    output: Annotated[Path, tyro.conf.arg(aliases=['-o'])] = Path('struct')
    """Directory where to write the file"""

    def load_env(self):
        """Load environment variables."""
        if (filename := os.getenv('NAUTILUS_ASTROCHEM_FILENAME')) is not None:
            self.filename = Path(filename)
        if (output := os.getenv('NAUTILUS_ASTROCHEM_OUTPUT')) is not None:
            self.output = Path(output)


def write_abundances(da: DataArray, output: Path) -> None:
    """Write the abundances of a species to a file."""

    with output.open('w', encoding='utf-8') as f:
        f.write(
            '! time [year]; Each column is the abundance (relative to H) [number ratio] for several spatial positions\n'
        )

        for i, t in enumerate(da.time):
            f.write(' ')  # Leading space
            f.write(f'{t:.3E} ')
            f.write(' '.join(f'{a:.6E}' for a in da.isel(time=i).values))
            f.write('\n')


def write_col_dens(da: DataArray, output: Path) -> None:
    molecules = ('H', 'H2', 'CO', 'N2')

    with output.open('w', encoding='utf-8') as f:
        f.writelines((
            '! time [year]; ',
            ' '.join(f'{mol} column density (cm-2)' for mol in molecules),
            '\n',
        ))

        for i, t in enumerate(da.time):
            f.write(' ')  # Leading space
            f.write(f'{t:.3E} ')
            f.write(' '.join(f'{da.isel(time=i).sel(mol_column_density=mol).values: <26}' for mol in molecules))
            f.write('\n')


def write_rates(
    rate_coeffs: DataArray,
    rates: DataArray,
    reaction_lines: DataArray,
    reaction_id: DataArray,
    reaction_type: DataArray,
    output_rate_coeffs: Path,
    output_rates: Path,
) -> None:
    """Write the rates of a species to a file."""

    rate_coeffs: DataArray = convert_to_proper_units(rate_coeffs)
    time = rate_coeffs.time

    with (
        output_rate_coeffs.open('w', encoding='utf-8') as f_rate_coeffs,
        output_rates.open('w', encoding='utf-8') as f_rates,
    ):
        line = f'{"".ljust(85)}Time (year)  {"  ".join(f"{a:.4E}" for a in time.values)}\n'

        f_rate_coeffs.write(line)
        f_rates.write(line)

        for idx, reaction_line in enumerate(reaction_lines):
            end_line = f' {reaction_id.values[idx]:4d} {reaction_type.values[idx]:2d}\n'
            f_rate_coeffs.write(
                f'{reaction_line.values}'  # pyright: ignore[reportImplicitStringConcatenation]
                f'  {"  ".join(f"{val:.4E}" for val in rate_coeffs.isel(reactions=idx).values)}'
                f'{end_line}'
            )
            f_rates.write(
                f'{reaction_line.values}'  # pyright: ignore[reportImplicitStringConcatenation]
                f'  {"  ".join(f"{val:.4E}" for val in rates.isel(reactions=idx).values)}'
                f'{end_line}'
            )


def write_struct(ds: Dataset, output: Path) -> None:
    with output.open('w', encoding='utf-8') as f:
        f.write(
            """! time     ; gas temperature ; dust temperature ; H density  ; visual extinction ; CR ionization rate
!  [year]  ;       [K]       ;         [K]      ; [part/cm^3] ;           [mag]   ;       [s-1] \n"""
        )

        for values in zip(
            ds.time,
            ds.gas_temperature,
            ds.dust_temperature,
            ds.H_number_density,
            ds.visual_extinction,
            ds.CR_IONISATION_RATE_1D,
            strict=True,
        ):
            f.write(' ')  # Leading space
            f.write('  '.join(f'{val:.3E}' for val in values))
            f.write(' \n')


def extend_species_for_reactions(species: DataArray) -> DataArray:

    return xr.concat(
        [
            xr.DataArray(['YYY'], dims='species', coords={'species': ['YYY']}),
            species,
            xr.DataArray(['XXX'], dims='species', coords={'species': ['XXX']}),
        ],
        dim='species',
    )


def get_reactions_as_str(network: Dataset, species: DataArray) -> DataArray:

    reactants = (
        species.isel(species=network['reaction_reactants']).astype(str).str.ljust(12).str.join(dim='reactants', sep='')
    )
    products = (
        species.isel(species=network['reaction_products']).astype(str).str.ljust(12).str.join(dim='products', sep='')
    )

    return xr.concat([reactants, products], dim='type').str.join(dim='type', sep='')
