cmake_minimum_required(VERSION 3.22)

project(Nautilus VERSION 2.0.0
        LANGUAGES Fortran
        DESCRIPTION "1D gas-grain chemical model")

include(cmake/versionFromGit.cmake)

# Possible variable to enable
# SHOW_DEFAULT_FLAGS (bool) : Enable outputs of the flags used.
# USE_BLAS           (bool) : Enable BLAS for building OPKD.

set(CMAKE_Fortran_MODULE_DIRECTORY ${PROJECT_BINARY_DIR}/include)

enable_testing()

include(cmake/compiler.cmake)
include(cmake/install.cmake)

add_subdirectory(src)
include(doc/documentation.cmake)
