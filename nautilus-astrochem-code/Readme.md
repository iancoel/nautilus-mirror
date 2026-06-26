# Nautilus gas-grain code for astrochemistry

[![Meson](https://img.shields.io/badge/Meson-%23007ACC.svg?style=for-the-badge&logo=meson&logoColor=white)](https://mesonbuild.com/)
![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python%3E=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)

Fortran binaries for the Nautilus gas-grain astrochemistry code.

[![IN2P3](https://img.shields.io/badge/IN2P3-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)
[![view - IN2P3 Doc](https://img.shields.io/badge/doc-Public-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/pnautilus "Go to live project documentation")
[![view - Documentation](https://img.shields.io/badge/Doc-2.0.1-blue?style=for-the-badge)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus/-/package_files/22892/download "Go to project public documentation")
[![Open in Dev Containers](https://img.shields.io/badge/Dev%20Containers-Open-green?style=for-the-badge&logo=linuxcontainers)](https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)

<!-- Reference badge devcontainer: https://code.visualstudio.com/docs/devcontainers/create-dev-container#_add-an-open-in-dev-container-badge -->

This package is part of the [Nautilus](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus) project.
It ships the compiled Fortran binaries of
the [Nautilus gas-grain code](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus/-/tree/main/nautilus-astrochem-code)
for astrochemistry: `nautilus_code` and `nautilus_rates_netcdf`.

> [!important]
> You are not meant to call these binaries directly.
> Install the [nautilus-astrochem](https://pypi.org/project/nautilus-astrochem) package instead:
> it drives these binaries and adds plotting and post-processing.

## Installation

This package is a dependency of `nautilus-astrochem`; you normally install it through that
package rather than on its own.

We provide pre-built wheels for the most common platforms.
When no wheel matches your platform, or if you force a build from the source,
the binaries are compiled during installation, so you must provide:

- a Fortran compiler, and
- the netcdf library for Fortran.

Only `gfortran` with `netcdf-fortran` is tested for now.

- on Ubuntu: `apt install gfortran libnetcdff-dev`
- on macOS: `brew install gcc netcdf-fortran` or `sudo port install gcc14 netcdf-fortran`

## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr
