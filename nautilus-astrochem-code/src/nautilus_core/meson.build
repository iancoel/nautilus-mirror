# Define the library containing the main routines of nautilus.

sources = [
    'dust_temperature_module.f90',
    'input_output.f90',
    'nautilus_main.f90',
    'ode_solver.f90',
    'shielding.f90',
    'structure.f90',
    'chemistry-14-21.f90',
]

nautilus_core_lib = library(
    'nautilus_core',
    sources,
    dependencies: [git_infos_dep, nautilus_io_dep, nautilus_global_dep],
    install: false,
)

nautilus_core_dep = declare_dependency(
    link_with: nautilus_core_lib,
    dependencies: [git_infos_dep, nautilus_io_dep, nautilus_global_dep],
)
