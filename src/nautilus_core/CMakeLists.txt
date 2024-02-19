file(GLOB NAUTILUS_CORE_SRC *.f90)

add_library(nautilus_core OBJECT ${NAUTILUS_CORE_SRC})
target_link_libraries(nautilus_core PRIVATE nautilus::git_infos)
target_compile_options(nautilus_core PRIVATE ${Nautilus_FLAGS})
add_library(nautilus::core ALIAS nautilus_core)

#target_compile_options(nautilus_core PUBLIC ${MY_COMPILE_OPTIONS})