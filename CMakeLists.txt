cmake_minimum_required(VERSION 3.22)

project(nautilus VERSION 1.0)

enable_language(Fortran)

include(cmake/compiler.cmake)
include(cmake/install.cmake)

set(CMAKE_Fortran_MODULE_DIRECTORY ${PROJECT_BINARY_DIR}/include)

# It would be nice to have automated tests
enable_testing()

add_subdirectory(src)
