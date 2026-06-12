# Nautilus gas-grain code for astrochemistry

[![Meson](https://img.shields.io/badge/Meson-%23007ACC.svg?style=for-the-badge&logo=meson&logoColor=white)](https://mesonbuild.com/)
![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python%3E=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)

Nautilus gas-grain code for astrochemistry.

[![IN2P3](https://img.shields.io/badge/IN2P3-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)
[![view - IN2P3 Doc](https://img.shields.io/badge/doc-Public-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/pnautilus "Go to live project documentation")
[![view - Documentation](https://img.shields.io/badge/Doc-2.0.1-blue?style=for-the-badge)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus/-/package_files/22892/download "Go to project public documentation")
[![Open in Dev Containers](https://img.shields.io/badge/Dev%20Containers-Open-green?style=for-the-badge&logo=linuxcontainers)](https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)

<!-- Reference badge devcontainer: https://code.visualstudio.com/docs/devcontainers/create-dev-container#_add-an-open-in-dev-container-badge -->

This package is part of the [Nautilus](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus) project.

This package provides the `nautilus-astrochem` command, a front-end to the Fortran simulation binaries shipped by the
companion package `nautilus-astrochem-code` (`nautilus_code`, `nautilus_rates_netcdf`),
plus plotting and post-processing helpers built on xarray.

## Getting started

To get started with `nautilus-astrochem`, we offer a
repository, [nautilus-examples](https://gitlab.in2p3.fr/alexandre.mechineau/nautilus-examples),
with examples of use cases ready to run.
You get access to the companion website [nautilus-examples Web](https://nautilus-examples-1df2da.pages.in2p3.fr/),
where the content of the documentation is available.

## Usage

```shell
nautilus-astrochem run --help        # run a simulation
nautilus-astrochem run-rates --help  # compute reaction rates
nautilus-astrochem plot --help       # plot abundances / major reactions
nautilus-astrochem clean --help      # clean simulation intermediates
nautilus-astrochem init --help       # initialize a new simulation from default
nautilus-astrochem version           # Get version of the code
```

## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr
