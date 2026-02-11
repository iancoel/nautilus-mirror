# Define the library containing the opkd implementation.

project('opkd', 'fortran', meson_version : '>=1.10',
        version : 'latest',
        default_options : ['buildtype=release',
                           'b_ndebug=true',
                           'warning_level=0',
                           # -std=legacy: -Wargument-mismatch/-fallow-argument-mismatch, treat `Type mismatch in argument` as warning
                           'fortran_std=legacy',
                           'default_library=static'
        ])

use_blas = get_option('use_blas')

# Compiler-specific flags
if meson.get_compiler('fortran').get_id() == 'gcc'
    args = []
    # -w: suppress all warnings (The previous one was the only one raised)
    args += ['-w']
    # supress:
    #  - note: code may be misoptimized unless ‘-fno-strict-aliasing’ is used
    #  - note: ‘...’ was previously declared here
    # TODO: try `-fno-strict-aliasing`
    args += ['-fcompare-debug-second']

    add_project_arguments(args, language : 'fortran')
    add_project_link_arguments(args, language : 'fortran')
endif

# Default source files
sources = files(
    'opkdmain.f90', 'opkda1.f90', 'opkda2.f90', 'opkda2-linpack.f90'
)

# define blas dependency
blas_dep = dependency(
    'blas',
    required : use_blas.enabled(), # if `true`, hard constraint

)

if not blas_dep.found() or use_blas.disabled()
    # add blas alternative
    warning('Not using system blas implementation')
    sources += files('opkda2-blas.f90')
endif

# create library
opkd_lib = library(
    'opkd',
    sources,
    dependencies : (blas_dep.found() and not use_blas.disabled()) ? [blas_dep] : [],
)

# expose dependency
opkd_dep = declare_dependency(
    link_with : opkd_lib,
)
