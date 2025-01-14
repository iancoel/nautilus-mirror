# Define the library containing the main routines of nautilus.

file(GLOB NAUTILUS_CORE_SRC *.f90)

add_library(nautilus_core ${NAUTILUS_CORE_SRC})

target_link_libraries(nautilus_core
        PRIVATE nautilus::git_infos
        PUBLIC nautilus::io
        PUBLIC nautilus::global)
target_compile_options(nautilus_core PRIVATE ${Nautilus_FLAGS})
set_property(TARGET nautilus_core PROPERTY POSITION_INDEPENDENT_CODE ON)

add_library(nautilus::core ALIAS nautilus_core)
