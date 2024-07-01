#[[
This file take care of building the documentation.
]]

find_package(Doxygen COMPONENTS dot)

# We replace env variable inside the original file with their current values.
set(doxyfile_in ${CMAKE_CURRENT_SOURCE_DIR}/doc/doxygen.conf)
set(doxyfile ${CMAKE_CURRENT_BINARY_DIR}/Doxyfile)
configure_file(${doxyfile_in} ${doxyfile} @ONLY)

add_custom_target(doc
        COMMAND ${DOXYGEN_EXECUTABLE} ${doxyfile}
        WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
        COMMENT "Generating API documentation with Doxygen"
        VERBATIM)
