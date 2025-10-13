add_subdirectory(opkd) # Expose `nautilus::opkd`

add_library(nautilus::vendors::opkd ALIAS vendor-opkd)
