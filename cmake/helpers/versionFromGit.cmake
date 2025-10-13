# This script allow to use `dunamai` to get the version from the git history.
# Two fallback are implemented, the first use CMAKE_PROJECT_VERSION, the second default to a default version string.

include_guard(GLOBAL)

find_program(UVX "uvx")

if (UVX)
    execute_process(
            COMMAND ${UVX} dunamai@latest from git --style pep440 --pattern default-unprefixed --bump
            WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
            OUTPUT_VARIABLE PROJECT_VERSION
            OUTPUT_STRIP_TRAILING_WHITESPACE
            RESULT_VARIABLE DUNAMAI_RESULT
    )
endif ()

if (NOT DUNAMAI_RESULT EQUAL 0)
    message(WARNING "Failed to get version using dunamai: ${DUNAMAI_RESULT}, will fallback to CMAKE_PROJECT_VERSION or 0.0.0")

    if (NOT CMAKE_PROJECT_VERSION)
        set(PROJECT_VERSION "0.0.0") # Set a default version
    endif ()
endif ()

message(STATUS "Project version: ${PROJECT_VERSION}")
