# Implementation of the IO.
find_package(NetCDF COMPONENTS Fortran)
add_library(nautilus-impl-io impl_netcdf_io.f90 impl_default_io.f90)
target_link_libraries(nautilus-impl-io
        PRIVATE NetCDF::NetCDF_Fortran
        PRIVATE nautilus::global)
set_property(TARGET nautilus-impl-io PROPERTY POSITION_INDEPENDENT_CODE ON)

# Define the library for the public interface of the IO. Do the dispatching to the proper implementation.
add_library(nautilus-io nautilus_io.f90)
target_link_libraries(nautilus-io
        PRIVATE nautilus-impl-io
        PRIVATE nautilus::global)
set_property(TARGET nautilus-io PROPERTY POSITION_INDEPENDENT_CODE ON)

add_library(nautilus::io ALIAS nautilus-io)
