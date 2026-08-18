---
title: Project structure
icon: lucide/folder-tree
---

The code is written in Fortran and uses Python for distribution and post-processing.

The code is split in 2 directories. One provides the Fortran code and its distribution as a Python package.
The other provides the Python code and its distribution as a Python package.
The other one provides the tools to run the code and post-process the results.

---

## :lucide-folder: `nautilus-astrochem-code/`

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

---

## :lucide-folder: `nautilus-astrochem/`

This directory provides a convenient command-line interface for running simulations and plotting their output.

```{ .tree .no-copy }
nautilus-astrochem
  nautilus_astrochem        # Python package
    __init__.py
  pyproject.toml
```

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
