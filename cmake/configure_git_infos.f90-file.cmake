find_package(Git ${FIND_QUIETLY_FLAG} ${FIND_REQUIRED_FLAG})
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
	configure_file ("${CMAKE_ARGV3}/cmake/git_infos.f90.in"
		"${CMAKE_ARGV4}/git_infos.f90" )
	message( "Successfully created git_infos.f90 file contating current build git information")
else()
	message( ERROR "Git not found, couldn't generate git_infos.f90")
endif(GIT_FOUND)
