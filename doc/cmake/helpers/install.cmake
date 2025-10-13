# This file configure the default `CMAKE_INSTALL_PREFIX`.

if (CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX ${CMAKE_SOURCE_DIR} CACHE PATH "Using ${CMAKE_SOURCE_DIR} as default installation directory" FORCE)
endif (CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)

message("Using " ${CMAKE_INSTALL_PREFIX} " for default installation directory.")
