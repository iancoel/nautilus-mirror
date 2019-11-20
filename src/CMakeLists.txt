if(CMAKE_BUILD_TYPE MATCHES "^[Dd]ebug")
	set(MY_COMPILE_OPTIONS -pg -pedantic-errors -Wall -Wconversion -Wextra -Wunreachable-code
		-fbacktrace -g3 -fbounds-check -O0 -fstack-protector-all -fno-automatic
		-Wuninitialized -ftrapv -fno-automatic -fimplicit-none
) # commented options : -ffpe-trap=invalid,zero,overflow,underflow because most of the time, this is not a bug.
else()
	set(MY_COMPILE_OPTIONS -ffast-math -pipe -finit-real=nan)
endif()

add_custom_target(git_infos_file ALL
	COMMAND cmake -P ${CMAKE_SOURCE_DIR}/cmake/configure_git_infos.f90-file.cmake ${CMAKE_SOURCE_DIR} ${CMAKE_CURRENT_BINARY_DIR}
	VERBATIM
)
execute_process(COMMAND cmake -P ${CMAKE_SOURCE_DIR}/cmake/configure_git_infos.f90-file.cmake ${CMAKE_SOURCE_DIR} ${CMAKE_CURRENT_BINARY_DIR})
set(NAUTILUS_CORE_SRC
	dust_temperature_module.f90
	${CMAKE_CURRENT_BINARY_DIR}/git_infos.f90
	global_variables.f90
	input_output.f90
	iso_fortran_env.f90
	nautilus_main.f90
	numerical_types.f90
	ode_solver.f90
	shielding.f90
	structure.f90
	utilities.f90)
add_library(nautilus_core OBJECT ${NAUTILUS_CORE_SRC})
target_compile_options(nautilus_core PUBLIC ${MY_COMPILE_OPTIONS})
add_dependencies(nautilus_core git_infos_file)

# List of executables to build
# CAUTION: each item in PROGRAM_NAMES needs a matching _SRC variable specifying 
#          the source source files required to build it
set( PROGRAM_NAMES
	nautilus
	nautilus_outputs
	nautilus_select_outputs
	nautilus_rates
	nautilus_major_reactions
	nautilus_trace_major)

# Specify each executable's source files
# CAUTION: make sure there is one and only one _SRC item set here for every item set in PROGRAM_NAMES
set(nautilus_SRC                 nautilus.f90 opkda1.f90 opkda2.f90 opkdmain.f90)
set(nautilus_outputs_SRC         nautilus_outputs.f90)
set(nautilus_select_outputs_SRC  nautilus_select_outputs.f90)
set(nautilus_rates_SRC           nautilus_rates.f90)
set(nautilus_major_reactions_SRC nautilus_major_reactions.f90)
set(nautilus_trace_major_SRC     nautilus_trace_major.f90)

# Build the executables. 
foreach(program ${PROGRAM_NAMES})
	add_executable(${program}  $<TARGET_OBJECTS:nautilus_core> ${${program}_SRC})
	target_compile_options(${program} PRIVATE ${MY_COMPILE_OPTIONS})
endforeach(program)

install(TARGETS ${PROGRAM_NAMES}
        RUNTIME DESTINATION bin
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib)

# Compile test program(s) and add it/them to test suite
#add_executable(nautilus_test test/nautilus_main_test.f90)
#target_link_libraries(nautilus_test $<TARGET_OBJECTS:nautilus_core>)
#add_test(nautilus_test nautilus_test)
