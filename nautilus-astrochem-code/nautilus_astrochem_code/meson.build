# Enable python packaging

## Fast exit
if not get_option('enable_python')
    pkg_install_dir = get_option('bindir')
    subdir_done()
endif

nautilus_pkg_name = 'nautilus_astrochem_code'
nautilus_pkg_pure = false

# Install the executables inside the python package so the shared
# libraries vendored by auditwheel/delocate resolve via package-relative
# paths. Console-script entry points expose them on PATH.
py = import('python').find_installation(pure: nautilus_pkg_pure)
pkg_install_dir = py.get_install_dir(pure: nautilus_pkg_pure) / nautilus_pkg_name / 'binaries'

py.install_sources(
    '__init__.py',
    'cli.py',
    'py.typed',
    subdir: nautilus_pkg_name,
)

# 'binaries' subpackage
py.install_sources(
    'binaries' / '__init__.py',
    'binaries' / 'binary.py',
    'binaries' / 'nautilus_ascii.py',
    'binaries' / 'nautilus_code.py',
    'binaries' / 'nautilus_rates.py',
    'binaries' / 'utils.py',
    subdir: nautilus_pkg_name / 'binaries',
)

summary(
    {'binaries installed to': pkg_install_dir},
    section: 'Python packaging',
)
