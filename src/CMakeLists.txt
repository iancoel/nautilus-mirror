#if(CMAKE_BUILD_TYPE MATCHES "^[Dd]ebug")
#	set(MY_COMPILE_OPTIONS -pg -pedantic-errors -Wall -Wconversion -Wextra -Wunreachable-code
#		-fbacktrace -g3 -fbounds-check -O0 -fstack-protector-all -fno-automatic
#		-Wuninitialized -ftrapv -fno-automatic -fimplicit-none -Wno-tabs -w
#) # commented options : -ffpe-trap=invalid,zero,overflow,underflow because most of the time, this is not a bug.
#else()
#	set(MY_COMPILE_OPTIONS -ffast-math -pipe -finit-real=nan)
#endif()
#
#message("MY_COMPILE_OPTIONS: ${MY_COMPILE_OPTIONS}")


add_subdirectory(git_infos)
add_subdirectory(opkd)
add_subdirectory(nautilus_core)


#set(NAUTILUS_CORE_SRC
#	dust_temperature_module.f90
#	${CMAKE_CURRENT_BINARY_DIR}/git_infos.f90
#		nautilus_core/global_variables.f90
#		nautilus_core/input_output.f90
#		nautilus_core/iso_fortran_env.f90
#		nautilus_core/nautilus_main.f90
#		nautilus_core/numerical_types.f90
#		nautilus_core/ode_solver.f90
#		nautilus_core/shielding.f90
#		nautilus_core/structure.f90
#		nautilus_core/utilities.f90)
#add_library(nautilus_core OBJECT ${NAUTILUS_CORE_SRC})
#target_compile_options(nautilus_core PUBLIC ${MY_COMPILE_OPTIONS})
#add_dependencies(nautilus_core git_infos_file)
#
## List of executables to build
## CAUTION: each item in PROGRAM_NAMES needs a matching _SRC variable specifying
##          the source source files required to build it
set(PROGRAM_NAMES
        nautilus
        nautilus_outputs
        nautilus_select_outputs
        nautilus_rates
        nautilus_major_reactions
        nautilus_trace_major)

## Specify each executable's source files
## CAUTION: make sure there is one and only one _SRC item set here for every item set in PROGRAM_NAMES
set(nautilus_SRC                 nautilus.f90)
set(nautilus_outputs_SRC         nautilus_outputs.f90)
set(nautilus_select_outputs_SRC  nautilus_select_outputs.f90)
set(nautilus_rates_SRC           nautilus_rates.f90)
set(nautilus_major_reactions_SRC nautilus_major_reactions.f90)
set(nautilus_trace_major_SRC     nautilus_trace_major.f90)

## Specify each executable name that depends on nautilus::opkd
set(opkd_deps nautilus)

include(../cmake/debug.cmake)

## Build the executables.
foreach (program ${PROGRAM_NAMES})
    add_executable(${program} ${${program}_SRC})
    target_link_libraries(${program} PRIVATE nautilus::core $<$<IN_LIST:${program},${opkd_deps}>:nautilus::opkd>)
    target_compile_options(${program} PRIVATE ${Nautilus_FLAGS})
    print_target_compile_options(${program})
endforeach (program)

install(TARGETS ${PROGRAM_NAMES}
        RUNTIME DESTINATION bin
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib
)

# Compile test program(s) and add it/them to test suite
#add_executable(nautilus_test test/nautilus_main_test.f90)
#target_link_libraries(nautilus_test $<TARGET_OBJECTS:nautilus_core>)
#add_test(nautilus_test nautilus_test)
