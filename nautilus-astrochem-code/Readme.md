# Nautilus gas-grain code for astrochemistry

![Stable Version](https://img.shields.io/pypi/v/nautilus_astrochem_code?style=for-the-badge&label=Stable)
![Python Versions](https://img.shields.io/pypi/pyversions/nautilus_astrochem_code?style=for-the-badge&label=Python)

> Python CLI for the Nautilus gas-grain astrochemistry code.

[![](https://img.shields.io/badge/doc-Users-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/ "Science & Examples")
[![](https://img.shields.io/badge/doc-IN2P3-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/pnautilus "Public documentation")
[![](https://img.shields.io/badge/doc-Framagit-grey?style=for-the-badge)](https://wakelam.frama.io/nautilus "Private documentation")

This package is part of the [Nautilus](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus) project.

It provides the compiled Fortran binaries of
the [Nautilus gas-grain code](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus/-/tree/main/nautilus-astrochem-code)
for astrochemistry: `nautilus_code` and `nautilus_rates_netcdf`.

> [!IMPORTANT]
> You are not meant to call these binaries directly.
> Install the [nautilus-astrochem](https://pypi.org/project/nautilus-astrochem) package instead:
> it drives these binaries and adds plotting and post-processing.

## Getting started

To get started with `nautilus-astrochem-code`, we offer a repository
[nautilus-doc](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus-doc),
with scientific documentation and examples of use cases ready to run.
This repository is used to provide the [documentation website](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/),
where the content of the documentation is available.

## Installation

This package is a dependency of `nautilus-astrochem`; you normally install it through that
package rather than on its own.

### Common issues

We provide pre-built wheels for the most common platforms.
When no wheel matches your platform, or if you force a build from the source,
the binaries are compiled during installation, so you must provide:

- a Fortran compiler, and
- the netcdf library for Fortran.

Only `gfortran` with `netcdf-fortran` is tested for now.

- on macOS: `sudo port install gcc14 netcdf-fortran` or `brew install gcc netcdf-fortran`
- on Ubuntu: `apt install gfortran libnetcdff-dev`

## License

`nautilus-astrochem-code` is distributed under the MIT license (see [LICENSE](LICENSE)).
That license covers the Nautilus sources only.

The published wheels are built and repaired using `cibuildwheel`,
they carry third-party libraries that keep their own license.


## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr.
