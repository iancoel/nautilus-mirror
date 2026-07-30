---
title: Nautilus gas-grain code
---

[![Meson](https://img.shields.io/badge/Meson-%23007ACC.svg?style=for-the-badge&logo=meson&logoColor=white)](https://mesonbuild.com/)
![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python%3E=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)

This is the source repository for the Nautilus gas-grain astrochemistry code.
You can find the code at:

- [![IN2P3](https://img.shields.io/badge/IN2P3-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus):
    Public
- [![Framagit](https://img.shields.io/badge/Framagit-grey.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://framagit.org/Wakelam/nautilus):
    Private

## Getting the code

You can fetch the code using the following command:

```console
$ git clone git@framagit.org:Wakelam/nautilus.git
$ cd nautilus
```

## Description

The code is written in Fortran and uses Python for distribution and post-processing.

The code is split in 2 directories.
One provides the Fortran code and its distribution as a Python package.
The other provides the Python code and its distribution as a Python package.
The other one provides the tools to run the code and post-process the results.

This directory provides the core of the code:

```tree { .no-copy }
nautilus-astrochem-code
  nautilus_astrochem_code   # Expose through Python `nautilus_code`
    __init__.py
  src                       # Fortran source code
    meson.build
    nautilus.f90
  subprojects               # Provides external libraries
    opkd/
  pyproject.toml
  meson.build               # Build system
```

This directory provides a convenient command-line interface for running simulations and plotting their output.

```{ .tree .no-copy }
nautilus-astrochem
  nautilus_astrochem        # Python package
    __init__.py
  pyproject.toml
```

The following 2 directories provide example and data to use:

```{ .tree .no-copy }
example_simulation
  parameters.in
  abundances.in
  structure_evolution.dat  # Optional structure evolution
  1D_static.dat            # Optional 1D static data
```

```{ .tree .no-copy }
Networks
  kida.uva.2024_89
    activation_energies_refs.in
    gas_reactions.in
    gas_species.in
    grain_reactions.in
    grain_species.in
    readme.txt
    surface_parameters.in
```
