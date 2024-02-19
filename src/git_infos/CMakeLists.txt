find_package(Git QUIET)

if(GIT_FOUND)
    execute_process(COMMAND git rev-parse HEAD
            OUTPUT_VARIABLE GIT_COMMIT_ID
            ERROR_QUIET
            OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(COMMAND git rev-parse --abbrev-ref HEAD
            OUTPUT_VARIABLE GIT_BRANCH
            ERROR_QUIET
            OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(COMMAND git diff
            OUTPUT_VARIABLE GIT_DIFF
            ERROR_QUIET
            OUTPUT_STRIP_TRAILING_WHITESPACE)
    if( NOT GIT_DIFF )
        set(GIT_COMMIT_DIFFS "This is a pure version (without any local modifs)")
    else()
        set(GIT_COMMIT_DIFFS "/!\ There is non committed modifications")
    endif()
else()
    set(GIT_COMMIT_ID "")
    set(GIT_BRANCH "")
    set(GIT_DIFF "Files are not tracked with git!")
endif(GIT_FOUND)

configure_file(git_infos.f90.in git_infos.f90)
set_property(DIRECTORY PROPERTY CMAKE_CONFIGURE_DEPENDS git_infos.f90.in)

add_library(git_infos git_infos.f90)
set_target_properties(git_infos PROPERTIES POSITION_INDEPENDENT_CODE TRUE)
target_compile_options(git_infos PRIVATE ${Nautilus_FLAGS})

add_library(nautilus::git_infos ALIAS git_infos)