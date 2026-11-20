project(
    'Nautilus',
    ['fortran', 'c'],
    version: run_command('version.sh', 'get-vcs', check: true).stdout().strip(),
    default_options: [
        'b_pie=true',
        'b_lto=true',
        'b_lto_mode=thin',
        'warning_level=3',
        'default_library=static',
    ],
    meson_version: '>=1.9',
)
meson.add_dist_script('version.sh', 'set-dist', meson.project_version())


# Target the CPU of the build machine. Global (not project) arguments so the
# vendored `opkd` subproject is also built with them; must precede subproject().
if get_option('native')
    foreach lang : ['fortran', 'c']
        comp = meson.get_compiler(lang)
        # `-march=native` on x86_64, `-mcpu=native` where -march is unsupported (e.g. Apple Silicon gfortran)
        native_args = comp.first_supported_argument(
            '-march=native',
            '-mcpu=native',
        )
        # This seem to introduce an error of 1e-10
        if comp.has_argument('-ffp-contract=off')
            native_args += '-ffp-contract=off'
        endif

        add_global_arguments(native_args, language: lang)
        add_global_link_arguments(native_args, language: lang)

    endforeach
endif


# Common flags to optimize used by both, `nautilus` and `opkd`
# -ffast-math -finit-real=nan
## Flags recommended by maqao
# -funroll-loops -march=native

fc = meson.get_compiler('fortran')
if fc.get_id() == 'gcc'
    arg = '-ffree-line-length-0'
    if fc.has_argument(arg)
        add_project_arguments(arg, language: 'fortran')
    endif

    add_project_arguments('-fimplicit-none', language: 'fortran')
endif

if fc.get_id() == 'intel'
    args = []
    args += ['-diag-disable=10448']
    args += ['-Qparallel']

    add_project_arguments(args, language: 'fortran')
    add_project_link_arguments(args, language: 'fortran')
endif

# Use vendored package.
opkd_sp = subproject('opkd')
opkd_dep = opkd_sp.get_variable('opkd_dep')

if get_option('verify')
    warning('Check memory and float operations')
    add_project_arguments(
        [
            '-fcheck=all',
            '-fbounds-check',
            '-fstack-protector-all',
            '-fno-omit-frame-pointer',
            '-fbacktrace',
        ],
        language: 'fortran',
    )
    add_project_arguments(
        [
            '-finit-real=snan',
            '-ffpe-trap=invalid,zero,overflow',
        ],
        language: 'fortran',
    )
endif

# add python package
subdir('nautilus_astrochem_code')
# add fortran source
subdir('src')


# add doxygen doc
fs = import('fs')

if fs.exists('doc/meson.build')
    subdir('doc')
endif
