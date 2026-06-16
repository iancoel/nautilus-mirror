# Implementation of the IO.
netcdf_dep = dependency(
    'netcdf',
    required: true,
    language: 'fortran',
)

impl_io_sources = ['impl_netcdf_io.f90', 'impl_default_io.f90']
nautilus_io_sources = [
    'nautilus_io.f90',
]

nautilus_impl_io_lib = library(
    'nautilus_impl_io',
    impl_io_sources,
    dependencies: [netcdf_dep, nautilus_global_dep, git_infos_dep],
    install: false,
)

nautilus_io_lib = library(
    'nautilus_io',
    nautilus_io_sources,
    dependencies: [nautilus_global_dep],
    link_with: nautilus_impl_io_lib,
    install: false,
)

nautilus_io_dep = declare_dependency(link_with: nautilus_io_lib)
