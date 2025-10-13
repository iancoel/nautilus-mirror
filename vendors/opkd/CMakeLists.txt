# Define the library containing the opkd implementation.

add_library(vendor-opkd opkdmain.f90 opkda1.f90 opkda2.f90 opkda2-linpack.f90)

if(USE_BLAS)
    find_package(BLAS REQUIRED COMPONENTS Fortran)
    target_link_libraries(vendor-opkd PRIVATE BLAS::BLAS)
else()
    target_sources(vendor-opkd PRIVATE opkda2-blas.f90)
endif()

# FOR gfortran
# -std=legacy: -Wargument-mismatch/-fallow-argument-mismatch, treat `Type mismatch in argument` as warning
# -w: suppress all warnings (The previous one was the only one raised)
target_compile_options(vendor-opkd PRIVATE -O3 $<$<Fortran_COMPILER_ID:GNU>:-std=legacy -w> ${optimization_FLAGS})
