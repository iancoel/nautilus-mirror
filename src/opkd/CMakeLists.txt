file(GLOB SOURCE_OPKD *.f90)

add_library(opkd ${SOURCE_OPKD})

# Get the correct flag for suppressing `argument-mismatch`.
if (CMAKE_Fortran_COMPILER_VERSION VERSION_LESS 10)
    target_compile_options(opkd PRIVATE "$<$<Fortran_COMPILER_ID:GNU>:-Wargument-mismatch>")
else ()
    target_compile_options(opkd PRIVATE "$<$<Fortran_COMPILER_ID:GNU>:-fallow-argument-mismatch>")
endif ()

target_compile_options(opkd
        PRIVATE -std=gnu -O3 -ffast-math -pipe -finit-real=nan
        PRIVATE -Wconversion
        PRIVATE -w)

add_library(nautilus::opkd ALIAS opkd)