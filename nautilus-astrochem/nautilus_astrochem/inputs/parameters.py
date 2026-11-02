from __future__ import annotations

import tempfile
from contextlib import contextmanager
from pathlib import Path
from typing import TYPE_CHECKING, Any, ClassVar, Literal, Self, cast, get_args, get_origin

from loguru import logger
from pydantic import BaseModel, ConfigDict, field_serializer, model_validator

if TYPE_CHECKING:
    from collections.abc import Generator, Iterator
    from io import TextIOWrapper

    from pydantic.fields import FieldInfo


class FeaturesFlags(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        use_attribute_docstrings=True, validate_default=True, validate_assignment=True, extra='forbid'
    )

    structure_type: Literal['0D', '1D_no_diff'] = '0D'
    """0D, 1D_no_diff"""
    preliminary_test: bool = True
    """Will or will not do comprehensive tests before the simulation. Switch it off when launching thousands or simulations"""  # ruff: ignore[line-too-long]
    is_structure_evolution: bool = False
    """If 1, physical structure properties evolve with time, values come from structure_evolution.dat file that must exists"""  # ruff: ignore[line-too-long]
    grain_temperature_type: Literal['fixed', 'gas', 'table_evolv', 'table_1D', 'computed', 'computed_hocuk'] = 'fixed'
    """fixed, gas, table_evolv, table_1D, computed or computed_hocuk
fixed: Tgrain = initial_dust_temperature. ;
gas: Tgrain = Tgas ;
table_evolv: Tgrain is interpolated from structure_evolution.dat data file (5th optional column) ;
table_1D: Tgrain is read in the 1D_static. dat file (5th column) ;
computed: calculated from uv_flux and visual extinction by radiative equilibrium
computed_hocuk: computes the dust temperature using the approximation from Hocuk et al. (2017) (as a function of Av and UV_FLUX)."""  # ruff: ignore[line-too-long]
    is_3_phase: bool = True
    """0: 2 phase, 1: 3 phase"""
    is_compute_zeta: bool = True
    """Computation of zeta using equations 6 and 7 of  Clement et al. (2023) (1=activated)"""
    is_dust_1D: bool = False  # ruff: ignore[mixed-case-variable-in-class-scope]
    """Reading the grain abundance and the NH/AV factor in the 1D_static.dat file (mostly for disks)"""
    is_grain_reactions: bool = True
    """Accretion, grain surface reactions"""
    is_h2_adhoc_form: bool = False
    """Ad hoc formation of H2 on grain surfaces (1=activated)"""
    is_absorption_h2: Literal[0, 1] = 1
    """H2 self-shielding from Lee & Herbst (1996) (1=activated)"""
    is_absorption_co: Literal[0, 1, 2] = 2
    """CO self-shielding. (1: Lee & Herbst (1996),    2: Visser et al. (2009)"""
    is_absorption_n2: Literal[0, 1] = 1
    """N2 self-shielding from Li et al. (2013) (1=activated)"""
    is_photodesorb: bool = True
    """Switch to turn on the photodesorption of ices"""
    is_radiolysis: bool = True
    """Switch to turn on the radiolysis of ices"""
    is_chem_des: Literal[0, 1, 2, 3] = 3
    """Flag for chemical desorption (0: no desorption, 1: Garrod 2007, 2: Minissale et al. 2016, 3: Fredon et al. 2018)"""  # ruff: ignore[line-too-long]
    is_nondiffusive_chem: Literal[0, 1, 2] = 0
    """Flag for non-diffusive chemistry (0: none, 1: Jin & Garrod 2020, 2: Shingledecker et al. 2019)"""
    is_er_cir: bool = False
    """Switch to turn on Eley-Rideal and Complex Induced Reaction mechanisms (default=0: deactivated)"""
    grain_tunneling_diffusion: Literal[0, 1, 2] = 2
    """0=thermal; 1= QM for H and H2 only; 2=QM for all species depending on mass"""
    conservation_type: int = 0
    """0=only e- conserved; 1=elem #1 conserved, 2=elem #1 & #2, etc"""

    @model_validator(mode='after')
    def deprecated_2_phase(self) -> Self:
        if self.is_3_phase is False:
            logger.warning('is_3_phase=0, 2-phase is deprecated')

        return self

    @model_validator(mode='after')
    def check_is_grain_reactions_adhoc(self) -> Self:

        if (is_grain_reactions := self.is_grain_reactions) is False and (
            is_h2_adhoc_form := self.is_h2_adhoc_form
        ) is False:
            logger.warning(
                f'`{is_grain_reactions=}` is not compatible with `{is_h2_adhoc_form=}`, the code will behave as `is_h2_adhoc_form=True`'  # ruff: ignore[line-too-long]
            )

        return self

    @model_validator(mode='after')
    def check_structure_evolution_compatible_with_structure_type(self) -> Self:
        if self.is_structure_evolution and self.structure_type == '1D_no_diff':
            msg = "is_structure_evolution=True is not compatible with structure_type='1D_no_diff'"
            raise ValueError(msg)

        return self

    @model_validator(mode='after')
    def check_dust_1d_compatible_with_structure_evolution(self) -> Self:
        if self.is_dust_1D is False:
            return self

        if self.is_structure_evolution is True:
            msg = 'is_dust_1D=True is not compatible with is_structure_evolution=True'
            raise ValueError(msg)

        return self

    @model_validator(mode='after')
    def check_grain_temperature_type(self) -> Self:
        match self.grain_temperature_type:
            case 'table_1D':
                if self.structure_type != '1D_no_diff':
                    msg = "grain_temperature_type='table_1D' is not compatible with structure_type!='1D_no_diff'"
                    raise ValueError(msg)
            case 'table_evolv':
                if self.is_structure_evolution is False:
                    msg = "grain_temperature_type='table_evolv' is not compatible with is_structure_evolution=False"
                    raise ValueError(msg)
            case _:
                pass

        return self

    @field_serializer('*', mode='plain')
    def to_fortran(self, value: bool | int | str) -> int | str:  # ruff: ignore[boolean-type-hint-positional-argument, no-self-use]

        if isinstance(value, bool):
            return 1 if value else 0
        return value


class GasParameters(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        use_attribute_docstrings=True, validate_default=True, validate_assignment=True, extra='forbid'
    )

    initial_gas_density: float = 2.0e4
    """initial gas density [part/cm-3]"""
    initial_gas_temperature: float = 1.0e1
    """initial gas temperature [K]"""
    initial_visual_extinction: float = 1.5e1
    """initial visual extinction"""
    initial_cr_ionisation_rate: float = 1.3e-17
    """cosmic ray ionisation rate [s-1] (standard=1.3e-17)"""
    uv_flux: float = 1.0e0
    """Scale factor for the UV flux, in unit of the reference flux (1.=nominal)"""

    @field_serializer('*', mode='plain')
    def to_fortran(self, value: float) -> str:  # ruff: ignore[no-self-use]
        return f' {value:.3E}'


class GrainParameters(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        use_attribute_docstrings=True, validate_default=True, validate_assignment=True, extra='forbid'
    )

    initial_dust_temperature: float = 1.0e1
    """initial dust temperature [K] when grain_temperature_type=fixed"""
    initial_dtg_mass_ratio: float = 1.0e-2
    """dust-to-gas ratio by mass"""
    sticking_coeff_neutral: float = 1.0
    """sticking coeff for neutral species"""
    sticking_coeff_positive: float = 0.0
    """sticking coeff for positive species"""
    sticking_coeff_negative: float = 0.0
    """sticking coeff for negative species"""
    grain_density: float = 3e0
    """mass density of grain material"""
    grain_radius: float = 1e-5
    """grain radius [cm]"""
    diffusion_barrier_thickness: float = 2.5e-8
    """Barrier thickness [cm]"""
    surface_site_density: float = 1.5e15
    """site density on one grain [cm-2]"""
    diff_binding_ratio_surf: float = 4e-1
    """Ratio used to compute the DIFFUSION_BARRIER from the BINDING_ENERGY if not known (surface species)"""
    diff_binding_ratio_mant: float = 8e-1
    """Ratio used to compute the DIFFUSION_BARRIER from the BINDING_ENERGY if not known  (mantle species)"""
    chemical_barrier_thickness: float = 1e-8
    """grain reaction activation energy barrier width. [cm]"""
    cr_peak_grain_temp: float = 7e1
    """peak grain temperature [K] (CR heating)"""
    cr_peak_duration: float = 1e-5
    """duration [s] of peak grain temperature"""
    Fe_ionisation_rate: float = 3e-14
    """(cosmic) Fe-ion--grain encounter [s-1 grain-1]
(for 0.1 micron grain) For cosmic photo desorptions, only Fe-ions are efficient to heat grains."""
    vib_to_dissip_freq_ratio: float = 1e-2
    """[no unit] The ratio of the surface-molecule bond frequency to the frequency at
which energy is lost to the grain surface. Used for the RRK (Rice Ramsperger-Kessel) desorption mechanism
(see Garrod el al. 2007 for more). Assumed to be 1% by default."""
    fraction_enthalpy1: float = 8e-2
    """Fraction of the enthalpy of reaction transferred to the product in case of 1 product for the chemical
evaporation of Fredon et al. See Wakelam & Tu (2026)"""
    fraction_enthalpy2: float = 2e-1
    """Fraction of the enthalpy of reaction transferred to the products in case of 2 products for the chemical
evaporation of Fredon et al."""
    ED_H2: float = 2.3e1
    """H2 binding energy over itself. Used for the desorption encounter mechanism. in K."""

    @field_serializer('*', mode='plain')
    def to_fortran(self, value: float) -> str:  # ruff: ignore[no-self-use]
        return f' {value:.3E}'


class SimulationParameters(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        use_attribute_docstrings=True, validate_default=True, validate_assignment=True, extra='forbid'
    )

    spatial_resolution: int = 1
    """If 1, we are in 0D, else, we are in 1D, with diffusion between gas boxes. Number of lines in 1D."""
    start_time: float = 1.0e0
    """[yrs] first output time"""
    stop_time: float = 1.0e7
    """[yrs] last output time"""
    nb_outputs: int = 64
    """Total number of outputs (used for linear or log spaced outputs)"""
    output_type: Literal['linear', 'log', 'table'] = 'log'
    """linear, log
linear: Output times are linearly spaced
log   : Outputs times are log-spaced"""
    relative_tolerance: float = 1e-4
    """Relative tolerance of the solver"""
    minimum_initial_abundance: float = 1e-40
    """default minimum initial fraction abundance"""

    @field_serializer('*', mode='plain')
    def to_fortran(self, value: float | str) -> str | int:  # ruff: ignore[no-self-use]
        if isinstance(value, float):
            return f' {value:.3E}'

        return value


class Parameters(BaseModel):
    model_config: ClassVar[ConfigDict] = ConfigDict(
        validate_default=True,
        extra='forbid',
        revalidate_instances='never',
    )

    features_flags: FeaturesFlags = FeaturesFlags()
    gas_parameters: GasParameters = GasParameters()
    grain_parameters: GrainParameters = GrainParameters()
    simulation_parameters: SimulationParameters = SimulationParameters()

    @model_validator(mode='after')
    def check_nb_outputs_compatible_with_structure_type(self) -> Self:
        if self.simulation_parameters.spatial_resolution != 1 and self.features_flags.structure_type == '0D':
            msg = "nb_outputs!=1 is not compatible with structure_type='0D'"
            raise ValueError(msg)
        return self

    @model_validator(mode='after')
    def check_output_type(self) -> Parameters:
        if self.simulation_parameters.output_type == 'table' and self.features_flags.is_structure_evolution is False:
            msg = "output_type='table' is not compatible with is_structure_evolution=False"
            raise ValueError(msg)
        return self

    @model_validator(mode='after')
    def diffusion_barrier_thickness_with_tunneling(self) -> Self:
        grain_tunneling_diffusion_mode = 2
        if self.features_flags.grain_tunneling_diffusion != grain_tunneling_diffusion_mode:
            return self

        recommended_thickness = 2.5e8

        if self.grain_parameters.diffusion_barrier_thickness < recommended_thickness:
            logger.warning(f"""
In the case of grain_tunneling_diffusion = {grain_tunneling_diffusion_mode},
we advise using a slightly larger value of {recommended_thickness:.3E} to limit the impact of the diffusion.""")

        return self

    @contextmanager
    def as_file(self, *, delete: bool = True) -> Generator[Path]:
        """Yield the path to a temporary file for `parameters.in`.
        The file is deleted when the context manager exits.

        'delete' -- whether the file is automatically deleted (default True).
        """

        with tempfile.NamedTemporaryFile(encoding='utf-8', mode='w', delete_on_close=False, delete=delete) as fp:
            fp.writelines(generate_parameters_content(self))
            fp.close()

            yield Path(fp.name)

    def get_unset(self) -> dict:
        return self.model_dump(exclude_unset=True, exclude_defaults=True)

    @classmethod
    def from_file(cls, path: str | Path) -> Parameters:
        """Parse a `parameters.in` file into a `Parameters` instance."""
        with Path(path).open(encoding='utf-8') as f:
            return parse_parameters_content(f)


def parse_parameters_content(f: TextIOWrapper) -> Parameters:  # ruff: ignore[complex-structure]
    UNMODELED_KEYS = {'netcdf_output_file'}  # ruff: ignore[non-lowercase-variable-in-function]

    # field name -> (group attribute name on Parameters, submodel class)
    FIELD_TO_GROUP: dict[str, tuple[str, type[BaseModel]]] = {  # ruff: ignore[non-lowercase-variable-in-function]
        field_name: (group_name, cast('type[BaseModel]', group_info.annotation))
        for group_name, group_info in Parameters.model_fields.items()
        for field_name in cast('type[BaseModel]', group_info.annotation).model_fields
    }

    def coerce_value(field_info: FieldInfo, raw: str) -> Any:  # ruff: ignore[any-type, too-many-return-statements]  # pyright: ignore[reportExplicitAny]
        annotation = field_info.annotation

        if get_origin(annotation) is Literal:
            sample = get_args(annotation)[0]
            if isinstance(sample, bool):
                return bool(int(raw))
            if isinstance(sample, int):
                return int(raw)
            return raw

        if annotation is bool:
            return bool(int(raw))
        if annotation is int:
            return int(raw)
        if annotation is float:
            return float(raw.replace('D', 'E').replace('d', 'e'))

        return raw

    # Transform file as dict of keys -> values.
    raw_values: dict[str, str] = {}
    for raw_line in f:
        line = raw_line.split('!', 1)[0]

        if '=' not in line or line.strip() == '':
            continue

        # Extract key, value
        key, _, value = line.partition('=')
        key = key.strip()
        value = value.strip()

        raw_values[key] = value

    group_kwargs: dict[str, dict[str, Any]] = {  # pyright: ignore[reportExplicitAny]
        group_name: {} for group_name in Parameters.model_fields
    }

    for key, value in raw_values.items():
        if key in UNMODELED_KEYS:
            continue

        target = FIELD_TO_GROUP.get(key)
        if target is None:
            logger.warning(f'Unknown parameter `{key}` in parameters.in, ignoring it')
            continue

        group_name, model_cls = target
        field_info = model_cls.model_fields[key]
        group_kwargs[group_name][key] = coerce_value(field_info, value)

    return Parameters(
        features_flags=FeaturesFlags(**group_kwargs['features_flags']),
        gas_parameters=GasParameters(**group_kwargs['gas_parameters']),
        grain_parameters=GrainParameters(**group_kwargs['grain_parameters']),
        simulation_parameters=SimulationParameters(**group_kwargs['simulation_parameters']),
    )


def generate_parameters_content(p: Parameters) -> Iterator[str]:
    """This generates the content of the parameter file."""

    def render_description(desc: str, *, dual_on_newline: bool) -> str:
        desc = desc.replace('\n', f'\n{"!" * (int(dual_on_newline) + 1)} ')
        return f' ! {desc}'

    def _render_parameter(k: str, instance: dict, field_info: FieldInfo, *, dual_on_newline: bool) -> str:

        description = (
            render_description(field_info.description, dual_on_newline=dual_on_newline)
            if field_info.description
            else ''
        )
        return f'{k} = {instance[k]}{description}\n'

    def render_parameter(instance: BaseModel, name: str, *, dual_on_newline: bool = False) -> str:
        return _render_parameter(
            name, instance.model_dump(), type(instance).model_fields[name], dual_on_newline=dual_on_newline
        )

    def render_group[T: BaseModel](
        instance_type: type[T],
        instance: T | None = None,
        skip_field: tuple[str, ...] | None = None,
        *,
        dual_on_newline: bool = False,
    ) -> Iterator[str]:
        if instance is None:
            instance = instance_type().model_dump()
        else:
            instance: dict = instance.model_dump()

        mf = instance_type.model_fields

        for k, field_info in mf.items():
            if skip_field is not None and k in skip_field:
                continue

            yield _render_parameter(k, instance, field_info, dual_on_newline=dual_on_newline)

    yield """!# ------------------------------------------------
!# Parameter file for various properties of the disk.
!# ------------------------------------------------
!# blanck line or with spaces will be skipped.
!# In fact, the only lines that matter are non commented lines with a
!# '=' character to distinguish the identificator and the value(s)
!# (each value must be separated with at least one space.
!# Line must not be longer than 80 character, but comments can be far
!# bigger than that, even on line with a parameter to read.
"""

    yield """
!*****************************
!*   Switch 2/3 phase model  *
!*****************************

"""

    yield render_parameter(p.features_flags, 'is_3_phase')

    yield """
!*****************************
!*          Switches         *
!*****************************

"""
    yield from render_group(FeaturesFlags, p.features_flags, skip_field=('is_3_phase', 'structure_type'))

    yield """
!*****************************
!*      1D and diffusion     *
!*****************************
!(diffusion is for species, not the structure)

"""

    yield render_parameter(p.features_flags, 'structure_type')
    yield render_parameter(p.simulation_parameters, 'spatial_resolution')

    yield """
!*****************************
!*    Gas phase parameters   *
!*****************************

"""
    yield from render_group(GasParameters, p.gas_parameters)
    yield """
!*****************************
!*      Grain parameters     *
!*****************************

"""
    yield from render_group(GrainParameters, p.grain_parameters, dual_on_newline=True)
    yield """
!*****************************
!*  Integration and Outputs  *
!*****************************

"""
    yield from render_group(SimulationParameters, p.simulation_parameters, skip_field=('spatial_resolution',))
