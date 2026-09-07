---
title: Project structure
icon: lucide/folder-tree
---

The code is written in Fortran and uses Python for distribution and post-processing.

The code is split in 2 main directories that are distributed as Python packages.
One provides the Fortran code the other one provides a user-friendly way to run the code and post process its output.

/// info

The project is organized as a monorepo, as `nautilus-astrochem` depends on `nautilus-astrochem-code`.
///

---

## :simple-python: `nautilus-astrochem-code/`

This directory provides the core of the code:

```tree { .no-copy }
nautilus-astrochem-code
  nautilus_astrochem_code   # Expose through Python `nautilus_code`
    __init__.py
    meson.build
  src                       # Fortran source code
    meson.build
    nautilus.f90
  subprojects               # Provides external libraries
    opkd/
  pyproject.toml
  meson.build               # Build system
```

This Python package exposes the following executables:

- `nautilus_code`: CLI allowing to run the code, manage the fortran binary internally.
- `nautilus_rates`: CLI allowing to extend the outputs, manage the fortran binary internally.

/// note

As this package is used to distribute the Fortran code, the Python part aims t be minimal.

As such, only the API/CLI interface to invoke the binaries is provided.
///

/// details-warning

For development purposes, this package allows developers to sideload binaries they compile themselves.

The end user is not expected to install this package directly, and is expected to use the `nautilus-astrochem` executable in any case.
///

---

## :simple-python: `nautilus-astrochem/`

This directory provides a convenient command-line interface for running simulations and plotting their output.

```{ .tree .no-copy }
nautilus-astrochem
  nautilus_astrochem        # Python package
    __init__.py
  pyproject.toml
```

This Python package exposes the following executables:

- `nautilus-astrochem`: CLI allowing to run simulations and post-process their output.

/// note

`nautilus-astrochem run` and `nautilus-astrochem run-rates` are implemented by `nautilus-astrochem-code`.
///

---

## :lucide-folder: `Networks/`

This directory provides a collection of chemistry networks.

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

---

## :lucide-folder: `example_simulation/`

This directory provides a ready to use example simulation:

```{ .tree .no-copy }
example_simulation
  parameters.in
  abundances.in
  structure_evolution.dat  # Optional structure evolution
  1D_static.dat            # Optional 1D static data
```

## :lucide-folder: `docs/`

This directory provides the documentation of the code.
The documentation is generated from the Markdown files in this directory,
using [zensical](https://github.com/zensical/zensical), a static site generator.

```{ .tree .no-copy }
docs
  index.md
  macros.py # Implements macros used in the documentation
  _extra    # css and js files
zensical.toml # Configuration file
```
