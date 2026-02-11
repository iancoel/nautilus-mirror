project(
    'Nautilus',
    ['fortran', 'c'],
    version : '2.0.0',
    default_options : [
        'b_pie=true',
        'b_lto=true',
        'b_lto_mode=thin',
        'warning_level=3',
    ],
    meson_version : '>=1.10',
)


# Use vendored package.
opkd_sp = subproject(
    'opkd',
    default_options : [
        'b_pie=true',
        'b_lto=true',
    ],
)
opkd_dep = opkd_sp.get_variable('opkd_dep')

if get_option('verify')
    message('Check memory and float operations')
    add_project_arguments(
        [
            '-fcheck=all',
            '-fbounds-check',
            '-fstack-protector-all',
            '-fno-omit-frame-pointer',
            '-fbacktrace',
        ],
        language : 'fortran'
    )
    add_project_arguments(
        [
            '-finit-real=snan',
            '-ffpe-trap=invalid,zero,overflow',
        ],
        language : 'fortran'
    )
endif

subdir('src')
