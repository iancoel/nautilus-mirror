add_subdirectory(git_infos) # Expose `nautilus::git_infos`
add_subdirectory(nautilus_global) # Expose `nautilus::global`
add_subdirectory(nautilus_io) # Expose `nautilus::io`
add_subdirectory(nautilus_core) # Expose `nautilus::core`


# Includes the tests
#add_subdirectory(tests)

# Add the executables
include(executables.cmake)
