cmake_minimum_required(VERSION 3.21)

project(Nautilus VERSION 2.0.0
        LANGUAGES C Fortran
        DESCRIPTION "1D gas-grain chemical model")

add_compile_options(-fcheck=all -fbounds-check -g3 -O0 -fstack-protector-all -fno-omit-frame-pointer -fbacktrace -Wall )
add_compile_options(-finit-real=snan -ffpe-trap=invalid,zero,overflow)



# Fix: Set the Fortran module directory
set(CMAKE_Fortran_MODULE_DIRECTORY ${PROJECT_BINARY_DIR}/include)

add_subdirectory(.)

if (USE_SYSTEM_LIBS)
    list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/cmake/deps)
endif ()

# Possible variable to enable
# SHOW_DEFAULT_FLAGS (bool) : Enable outputs of the flags used.
# USE_BLAS           (bool) : Enable BLAS for building OPKD.

# Testing
enable_testing()
#include(CTest)

# include(CTest)
add_subdirectory(vendors)
add_subdirectory(src)