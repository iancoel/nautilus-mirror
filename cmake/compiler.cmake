set(default_build_type "Release")

if (NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    message(STATUS "Setting build type to '${default_build_type}' as none was specified.")
    set(CMAKE_BUILD_TYPE "${default_build_type}" CACHE
            STRING "Choose the type of build." FORCE)
    # Set the possible values of build type for cmake-gui
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
            "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
endif ()

set(dialect -fimplicit-none -std=gnu)
set(common "")

set(suppress "")

set(debugMode -g3 -O0 -pedantic-errors
        -Wno-tabs -Wconversion -Wextra -Wunreachable-code -Wuninitialized -Wunused
        -fbacktrace -fbounds-check -fstack-protector-all -fno-automatic
        -ftrapv -fimplicit-none)
set(optimizedMode -O3 -ffast-math -pipe -finit-real=nan)
set(testMode -finit-real=nan)


if (CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(Nautilus_FLAGS ${dialect} ${debugMode})
else ()
    set(Nautilus_FLAGS ${dialect} ${optimizedMode})
endif ()

if (CMAKE_BUILD_TYPE STREQUAL "RelWithDebInfo")
    set(Nautilus_FLAGS ${Nautilus_FLAGS} -pg)
endif ()

set(INTERPROCEDURAL_OPTIMIZATION TRUE)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
