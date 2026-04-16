# Define the library containing the globals variables

sources = [
    'configuration.f90',
    'global_variables.f90',
    'numerical_types.f90',
    'utilities.f90',
]

nautilus_global_lib = library(
    'nautilus_global',
    sources,
    install: false,
)

nautilus_global_dep = declare_dependency(link_with: nautilus_global_lib)
