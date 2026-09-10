# Nautilus gas-grain code for astrochemistry

![Stable Version](https://img.shields.io/pypi/v/nautilus_astrochem?style=for-the-badge&label=Stable)
<!--![Python Versions](https://img.shields.io/pypi/pyversions/nautilus_astrochem?style=for-the-badge&label=Python)-->

![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python%3E=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)
[![Meson](https://img.shields.io/badge/Meson%3E=3.11-%23007ACC.svg?style=for-the-badge&logo=meson&logoColor=white)](https://mesonbuild.com/)

---

<!--[![](https://img.shields.io/badge/IN2P3-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus "Public git repository")-->
<!--[![](https://img.shields.io/badge/doc-Private-grey?style=for-the-badge)](https://framagit.org/Wakelam/nautilus "Private git repository")-->

[![](https://img.shields.io/badge/doc-Users-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/ "Science & Examples")
[![](https://img.shields.io/badge/doc-DEVELOPERS-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/pnautilus "Public documentation")
<!--[![](https://img.shields.io/badge/doc-Framagit-grey?style=for-the-badge)](https://wakelam.frama.io/nautilus "Private documentation")-->

---


## Introduction

In this repository we assume that you want to **edit the code**, for example, to implement new physical or chemical 
processes or reaction types.
> [!tip]
  If you only need to run the existing code we recommend you start with the [nautilus-doc](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus-doc) repository

## Quickstart

> [!important]
> The only requirement is the [`uv`](https://astral.sh/uv/) package manager. You can install it via:
>
> ```console
> $ curl -LsSf https://astral.sh/uv/install.sh | sh
> ```

Clone the repository:
```console
git clone https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus
```

Compile the fortran code:
```console
cd pnautilus
uv sync # this compiles the code
```

Run your first simulation:
```console
cd example_simulation
uv run nautilus-astrochem run
uv run nautilus-astrochem plot abundances --species CO
```

You can now modify the either:
- the fortran code in `nautilus-astrochem-code/src` or, 
- the Python wrappers in `nautilus-astrochem/`

Compile the modified fortran code:
```console
uv sync
```

Check your new results:
```console
cd example_simulation
uv run nautilus-astrochem run
uv run nautilus-astrochem plot abundances --species CO
```

## Documentation

Follow the online documentation, to get started:

- [![](https://img.shields.io/badge/doc-IN2P3-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/nautilus "Public documentation")
- [![](https://img.shields.io/badge/doc-Framagit-grey?style=for-the-badge)](https://wakelam.frama.io/nautilus "Private documentation")

## Contact

Requests or questions can be sent to <valentine.wakelam@u-bordeaux.fr>
