> This is an unofficial mirror of the Nautilus project,
> maintained solely to facilitate access to its source code.
> All credits belong to the original authors.
>
> Original repository:
> https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus


# Nautilus gas-grain code for astrochemistry

---

[![](https://img.shields.io/badge/doc-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/ "Documentation")

---

## Introduction

In this repository we assume that you want to **edit the code**, for example, to implement new physical or chemical
processes or reaction types.

> [!tip]
> If you only need to run the existing code we recommend you start with
> the [nautilus-doc](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus-doc) repository

## Quickstart

> [!important]
> The only requirement is the [`uv`](https://astral.sh/uv/) package manager. You can install it via:
>
> ```console
> $ curl -LsSf https://astral.sh/uv/install.sh | sh
> ```

Clone the repository:

```console
git clone https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus
```

Compile the fortran code:

```console
cd nautilus
# The following line seed the venv with expected packages (solve technical issues).
uv venv --clear && uv pip install meson-python ninja uv-dynamic-versioning
uv sync # this compiles the code
```

Run your first simulation:

```console
cd example_simulation
uv run nautilus-astrochem run
uv run nautilus-astrochem plot abundances --species CO
```

You can now modify either:

- the Fortran code in `nautilus-astrochem-code/src` or,
- the Python wrappers in
    - `nautilus-astrochem/nautilus-astrochem`
    - `nautilus-astrochem-code/nautilus-astrochem-code`

> [!NOTE]
> The previous paragraph make a distinction between Fortran and Python source,
> but behind the scene, everything is treated as Python packages.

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

## Using the code outside of this directory

The previous steps supposed that you ran the code in subdirectories of `nautilus`.
To use the code outside, the easiest way is to install it with `uv`,
you are expected to give the path to the `nautilus-astrochem` directory:

```console
uv tool install nautilus-astrochem/
```

> [!important]
> The `/` at the end is critical as we want to treat the name as a path and not a package name from PyPI.

You can also specify the full path:

```console
uv tool install ~/Documents/nautilus/nautilus-astrochem/
```

## Documentation

Follow the online documentation, to get started:

- [![](https://img.shields.io/badge/doc-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc "Documentation")

## Contact

Requests or questions can be sent to <valentine.wakelam@u-bordeaux.fr>
