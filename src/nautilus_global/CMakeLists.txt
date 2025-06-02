# Define the library containing the globals variables
add_library(nautilus_global global_variables.f90 numerical_types.f90 utilities.f90)

target_compile_options(nautilus_global PRIVATE ${Nautilus_FLAGS})
set_property(TARGET nautilus_global PROPERTY POSITION_INDEPENDENT_CODE ON)

add_library(nautilus::global ALIAS nautilus_global)
