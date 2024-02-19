function(print_target_compile_options TARGET_NAME)
    get_target_property(TARGET_COMPILE_OPTIONS ${TARGET_NAME} COMPILE_OPTIONS)
    if(TARGET_COMPILE_OPTIONS)
        message("Compilation options of target ${TARGET_NAME}: ${TARGET_COMPILE_OPTIONS}")
    else()
        message("No compilation options found for target ${TARGET_NAME}")
    endif()
endfunction()

message("CMAKE_BUILD_TYPE: ${CMAKE_BUILD_TYPE}")

print_target_compile_options(nautilus::opkd)
print_target_compile_options(nautilus::core)
print_target_compile_options(nautilus::git_infos)