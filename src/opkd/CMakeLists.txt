find_package(BLAS QUIET COMPONENTS Fortran)

add_library(opkd opkdmain.f90 opkda1.f90 opkda2.f90 opkda2-linpack.f90)

if (BLAS_FOUND AND USE_BLAS)
    message("OPKD build with BLAS")
    target_link_libraries(opkd PRIVATE BLAS::BLAS)
else ()
    target_sources(opkd PRIVATE opkda2-blas.f90)
endif ()

# FOR gfortran
# -std=legacy: -Wargument-mismatch/-fallow-argument-mismatch, treat `Type mismatch in argument` as warning
# -w: suppress all warnings (The previous one was the only one raised)
target_compile_options(opkd PRIVATE -O3
        $<$<Fortran_COMPILER_ID:GNU>:-std=legacy -w>
        ${optimization_FLAGS})

add_library(nautilus::opkd ALIAS opkd)
