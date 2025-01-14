from pathlib import Path
from typing import Literal, Self, TextIO, TypeAlias

from pydantic import BaseModel

from .loader import read_parameters_file
from .utils import fill_model, walk


GrainTemperatureType: TypeAlias = Literal['fixed', 'gas',
                                          'table_evolv', 'table_1D', 'computed', 'computed_hocuk']


class FeatureParameter(BaseModel):
    is_3_phase: bool  # 0: 2-phase, 1: 3-phase

    preliminary_test: Literal['0', '1']
    is_structure_evolution: Literal['0', '1']
    grain_temperature_type: GrainTemperatureType
    is_compute_zeta: Literal['0', '1']
    is_dust_1D: Literal['0', '1']
    is_grain_reactions: Literal['0', '1']
    is_h2_adhoc_form: Literal['0', '1']
    is_absorption_h2: Literal['0', '1']
    is_absorption_co: Literal['1', '2']
    is_absorption_n2: Literal['0', '1']
    is_photodesorb: Literal['0', '1']
    is_chem_des: Literal['0', '1']
    is_er_cir: Literal['0', '1']
    grain_tunneling_diffusion: Literal['0', '1', '2']
    conservation_type: int


class GasPhaseParameter(BaseModel):
    initial_gas_density: float  # particule/cm3
    initial_gas_temperature: float  # K
    initial_visual_extinction: float  # Magnitude
    initial_cr_ionisation_rate: float  # CR ionization rate in s-1
    x_ionisation_rate: float  # Xray ---------------------
    uv_flux: float


class GrainParameter(BaseModel):
    initial_dust_temperature: float  # K
    initial_dtg_mass_ratio: float  # dimensionless
    sticking_coeff_neutral: float
    sticking_coeff_positive: float
    sticking_coeff_negative: float
    grain_density: float  # g/cm3
    grain_radius: float  # cm
    diffusion_barrier_thickness: float  # cm
    surface_site_density: float  # number/cm2
    diff_binding_ratio_surf: float  # Ratio (dimensionless)
    diff_binding_ratio_mant: float  # Ratio (dimensionless)
    chemical_barrier_thickness: float  # cm
    cr_peak_grain_temp: float  # K
    cr_peak_duration: float  # s
    Fe_ionisation_rate: float
    vib_to_dissip_freq_ratio: float  # dimesionless
    ED_H2: float  # K


class OutputParameter(BaseModel):
    start_time: float  # yr
    stop_time: float  # yr
    nb_outputs: int
    output_type: Literal['linear', 'log']
    relative_tolerance: float
    minimum_initial_abundance: float


class Parameter(BaseModel):
    """Represent a `parameters.in` file."""
    features: FeatureParameter

    structure_type: Literal['0D', '1D_no_diff']
    spatial_resolution: int

    gas_phase_parameter: GasPhaseParameter
    grain_parameter: GrainParameter

    output_parameter: OutputParameter

    @classmethod
    def from_dir(cls, d: Path) -> Self:
        if not d.is_dir():
            raise FileNotFoundError(f'Directory not found: `{d}`')

        return cls.from_file(file=d / 'parameters.in')

    @classmethod
    def from_file(cls, file: Path):
        if not file.is_file():
            raise FileNotFoundError

        p = read_parameters_file(file)

        m = fill_model(cls, p, mutate_parameters=True)

        if p != {}:
            raise KeyError(f'Unused key present {list(p.keys())}')

        return m

    def dump(self, f: TextIO):
        def write_comment(v):
            l = f'* {v} *'

            f.write('\n')
            f.write(f'!{"*" * len(l)}\n')
            f.write(f'!{l}\n')
            f.write(f'!{"*" * len(l)}\n')
            f.write('\n')

        for k, v in walk(self, signal_recursive=True):
            if k is None:
                write_comment(v)
            elif isinstance(v, float):
                f.write(f'{k} = {v:.3E}\n')
            else:
                f.write(f'{k} = {v}\n')
