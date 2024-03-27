add_subdirectory(git_infos)
add_subdirectory(opkd)
add_subdirectory(nautilus_core)

# List of executables to build
# CAUTION: each item in PROGRAM_NAMES needs a matching _SRC variable specifying
#          the source source files required to build it
set(PROGRAM_NAMES
        nautilus_code
        nautilus_outputs
        nautilus_select_outputs
        nautilus_rates
        nautilus_major_reactions
        nautilus_trace_major)

## Specify each executable's source files
## CAUTION: make sure there is one and only one _SRC item set here for every item set in PROGRAM_NAMES
set(nautilus_code_SRC nautilus.f90)
set(nautilus_outputs_SRC nautilus_outputs.f90)
set(nautilus_select_outputs_SRC nautilus_select_outputs.f90)
set(nautilus_rates_SRC nautilus_rates.f90)
set(nautilus_major_reactions_SRC nautilus_major_reactions.f90)
set(nautilus_trace_major_SRC nautilus_trace_major.f90)

## Specify each executable name that depends on nautilus::opkd
set(opkd_deps nautilus_code)

## Build the executables.
foreach (program ${PROGRAM_NAMES})
    add_executable(${program} ${${program}_SRC})
    target_link_libraries(${program} PRIVATE nautilus::core $<$<IN_LIST:${program},${opkd_deps}>:nautilus::opkd>)
    target_compile_options(${program} PRIVATE ${Nautilus_FLAGS})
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
