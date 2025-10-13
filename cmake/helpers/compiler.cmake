#[[
This file configure the different compilation options.

Reference:
    - https://gcc.gnu.org/onlinedocs/gcc/Debugging-Options.html
    - https://gcc.gnu.org/onlinedocs/gfortran/Fortran-Dialect-Options.html
    - https://gcc.gnu.org/onlinedocs/gfortran/Error-and-Warning-Options.html
    - https://gcc.gnu.org/onlinedocs/gfortran/Code-Gen-Options.html
    - https://github.com/flang-compiler/f18-llvm-project/blob/not-main/flang/docs/OptionComparison.md
    - https://polyhedron.com/?page_id=175

Optimization:
    - `-finit-real=nan` , could be replaced with `-finit-real=snan -ffpe-trap`.

Note:
    The construct `$<$<Fortran_COMPILER_ID:Intel>:-diag-disable=10448>` allow to use the flag `-diag-disable=10448` when using an `Intel` compiler.
]]

set(default_build_type "Release")

if (NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    message(STATUS "Setting build type to '${default_build_type}' as none was specified.")
    set(CMAKE_BUILD_TYPE "${default_build_type}" CACHE
            STRING "Choose the type of build." FORCE)
    # Set the possible values of build type for cmake-gui
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
            "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
endif ()

# Add default compile options.
add_compile_options($<$<Fortran_COMPILER_ID:GNU>:-std=gnu>
        $<$<Fortran_COMPILER_ID:Intel>:-diag-disable=10448>
        $<$<Fortran_COMPILER_ID:Intel>:-Qparallel>
        $<$<Fortran_COMPILER_ID:GNU>:-fimplicit-none>
)
if (CMAKE_BUILD_TYPE STREQUAL "RelWithDebInfo")
    add_compile_options(-pg)
    add_compile_options(-coverage)
    add_link_options(-coverage)
endif ()


# This variable store the custom flags that we want to apply to all of our code.
set(Nautilus_FLAGS "")

# Common flags to optimize used by both, `nautilus` and `opkd`
set(optimization_FLAGS -ffast-math -finit-real=nan)
# Flags recommended by maqao
list(APPEND optimization_FLAGS -funroll-loops -march=native)

set(debug_FLAGS -O0 -pedantic-errors
        -Wno-tabs -Wconversion -Wextra -Wunreachable-code -Wuninitialized -Wunused
        -fbacktrace -fbounds-check -fstack-protector-all -fno-automatic
        -ftrapv)

if (CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(Nautilus_FLAGS ${debug_FLAGS})
else ()
    set(Nautilus_FLAGS ${optimization_FLAGS})
endif ()

set(INTERPROCEDURAL_OPTIMIZATION TRUE)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if (SHOW_DEFAULT_FLAGS)
    message("CMAKE_Fortran_FLAGS                : ${CMAKE_Fortran_FLAGS}")
    message("CMAKE_Fortran_FLAGS_RELEASE        : ${CMAKE_Fortran_FLAGS_RELEASE}")
    message("CMAKE_Fortran_FLAGS_DEBUG          : ${CMAKE_Fortran_FLAGS_DEBUG}")
    message("CMAKE_Fortran_FLAGS_MINSIZEREL     : ${CMAKE_Fortran_FLAGS_MINSIZEREL}")
    message("CMAKE_Fortran_FLAGS_RELWITHDEBINFO : ${CMAKE_Fortran_FLAGS_RELWITHDEBINFO}")
    message("Nautilus_FLAGS                     : ${Nautilus_FLAGS}")
    message("optimization_FLAGS                 : ${optimization_FLAGS}")
endif ()