cmake_minimum_required(VERSION 3.22)

project(nautilus VERSION 1.0
        LANGUAGES Fortran)

# SHOW_DEFAULT_FLAGS (bool) : Enable outputs of the flags used.
# USE_BLAS           (bool) : Enable BLAS for building OPKD.

set(CMAKE_Fortran_MODULE_DIRECTORY ${PROJECT_BINARY_DIR}/include)

enable_testing()

include(cmake/compiler.cmake)
include(cmake/install.cmake)
include(cmake/documentation.cmake)

add_subdirectory(src)
