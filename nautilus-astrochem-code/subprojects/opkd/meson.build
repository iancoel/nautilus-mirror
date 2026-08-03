# Define the library containing the opkd implementation.

project(
    'opkd',
    'fortran',
    meson_version: '>=1.9',
    version: 'latest',
    default_options: [
        'buildtype=release',
        'b_ndebug=true',
        'warning_level=0',
        # -std=legacy: -Wargument-mismatch/-fallow-argument-mismatch, treat `Type mismatch in argument` as warning
        'fortran_std=legacy',
    ],
)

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

    add_project_arguments(args, language: 'fortran')
    add_project_link_arguments(args, language: 'fortran')
endif

# Default source files
sources = files('opkdmain.f90', 'opkda1.f90', 'opkda2.f90', 'opkda2-linpack.f90')

# define blas dependency
blas_choice = get_option('blas')
have_blas = false
blas_dep = disabler()


if blas_choice == 'none'
    # explicitly disabled — leave have_blas false, blas_dep unset

elif blas_choice == 'openblas'
    blas_dep = dependency('openblas', required: true)
    have_blas = true

elif blas_choice == 'mkl'
    blas_dep = dependency('mkl-dynamic-lp64-seq', required: false)
    if not blas_dep.found()
        blas_dep = dependency(
            'MKL',
            method: 'cmake',
            modules: ['MKL::MKL'],
            required: true,
        )
    endif
    have_blas = true

elif blas_choice == 'accelerate'
    if host_machine.system() != 'darwin'
        error('Accelerate is only available on macOS')
    endif
    blas_dep = dependency('Accelerate', required: true)
    have_blas = true

elif blas_choice == 'flexiblas'
    blas_dep = dependency('flexiblas', required: true)
    have_blas = true

elif blas_choice == 'blis'
    blas_dep = dependency('blis', required: true)
    have_blas = true

elif blas_choice == 'netlib'
    blas_dep = dependency('blas', required: true)
    have_blas = true

elif blas_choice == 'auto'
    foreach name : ['openblas', 'flexiblas', 'mkl-dynamic-lp64-seq', 'blis']
        if not blas_dep.found()
            blas_dep = dependency(name, required: false)
        endif

    endforeach

    if not blas_dep.found() and host_machine.system() == 'darwin'
        blas_dep = dependency('Accelerate', required: false)
    endif

    if not blas_dep.found()
        blas_dep = dependency('blas', required: false)        # soft fallback now
    endif

    have_blas = blas_dep.found()
    if not have_blas
        warning('No BLAS implementation found; building without BLAS support')
    endif
endif

if not have_blas
    warning('Not using system BLAS implementation')
    sources += files('opkda2-blas.f90')
endif

if have_blas
    summary('Using BLAS', blas_dep, section: 'opkd')
endif

# create library
opkd_lib = library(
    'opkd',
    sources,
    dependencies: have_blas ? [blas_dep] : [],
)

# expose dependency
opkd_dep = declare_dependency(
    link_with: opkd_lib,
    link_args: ['-Wno-lto-type-mismatch'],
)
