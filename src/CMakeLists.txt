add_subdirectory(git_infos) # Expose `nautilus::git_infos`
add_subdirectory(nautilus_core) # Expose `nautilus::core`


# Includes the tests
#add_subdirectory(tests)

# Add the executables
include(executables.cmake)
