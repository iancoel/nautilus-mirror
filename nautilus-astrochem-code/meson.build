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

# Enable python packaging
if get_option('enable_python')
    nautilus_pkg_name = 'nautilus_astrochem_code'

    # Install the executables inside the python package so the shared
    # libraries vendored by auditwheel/delocate resolve via package-relative
    # paths. Console-script entry points expose them on PATH.
    py = import('python').find_installation(pure: false)
    pkg_install_dir = py.get_install_dir(pure: false) / nautilus_pkg_name

    py.install_sources(
        nautilus_pkg_name / '__init__.py',
        nautilus_pkg_name / 'cli.py',
        subdir: nautilus_pkg_name,
    )

    summary(
        {'binaries installed to': pkg_install_dir},
        section: 'Python packaging',
    )
else
    pkg_install_dir = get_option('bindir')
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

subdir('src')
subdir('doc')
