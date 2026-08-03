# Include git_infos subdirectory
subdir('git_infos')
subdir('nautilus_global')
subdir('nautilus_io')
subdir('nautilus_core')

executable(
    'nautilus_code',
    'nautilus.f90',
    dependencies: [nautilus_core_dep, opkd_dep],
    install: true,
    install_dir: pkg_install_dir,
)

executable(
    'nautilus_rates_netcdf',
    'nautilus_rates_netcdf.f90',
    dependencies: [nautilus_core_dep, netcdf_dep],
    install: true,
    install_dir: pkg_install_dir,
)

# Superseded by `nautilus_rates_netcdf`
executable(
    'nautilus_rates',
    'nautilus_rates.f90',
    dependencies: nautilus_core_dep,
    install: true,
    install_dir: pkg_install_dir,
)

# Disable with `-Denable_ascii_binaries=false`
# Those features are now replaced by their netcdf counterparts,
# or directly by the python cli.
if get_option('enable_ascii_binaries')

    executable(
        'nautilus_outputs',
        'nautilus_outputs.f90',
        dependencies: nautilus_core_dep,
        install: true,
        install_dir: pkg_install_dir,
    )
    executable(
        'nautilus_select_outputs',
        'nautilus_select_outputs.f90',
        dependencies: nautilus_core_dep,
        install: true,
        install_dir: pkg_install_dir,
    )
    executable(
        'nautilus_major_reactions',
        'nautilus_major_reactions.f90',
        dependencies: nautilus_core_dep,
        install: true,
        install_dir: pkg_install_dir,
    )
    executable(
        'nautilus_trace_major',
        'nautilus_trace_major.f90',
        dependencies: nautilus_core_dep,
        install: true,
        install_dir: pkg_install_dir,
    )
endif
