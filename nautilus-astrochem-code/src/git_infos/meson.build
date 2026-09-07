# Define the library containing the infos fetched from git.

git_program = find_program('git', required: false)

if git_program.found()
    git_commit = run_command(git_program, 'rev-parse', 'HEAD', check: false).stdout().strip()
    git_branch = run_command(
        git_program,
        'rev-parse',
        '--abbrev-ref',
        'HEAD',
        check: false,
    ).stdout().strip()
    git_diff_out = run_command(git_program, 'diff', check: false).stdout().strip()

    if git_diff_out == ''
        git_modifs = 'This is a pure version (without any local modifs)'
    else
        git_modifs = '/!\\ There is non committed modifications'
    endif
else
    git_commit = ''
    git_branch = ''
    git_modifs = 'Files are not tracked with git!'
endif

sources = configure_file(
    input: 'git_infos.f90',
    output: 'git_infos_templated.f90',
    configuration: {
        'GIT_COMMIT': git_commit,
        'GIT_BRANCH': git_branch,
        'GIT_MODIFS': git_modifs,
    },
)

git_infos_lib = library('git_infos', sources, install: false)

git_infos_dep = declare_dependency(link_with: git_infos_lib)
