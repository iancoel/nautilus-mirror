# Nautilus gas-grain code for astrochemistry

![Stable Version](https://img.shields.io/pypi/v/nautilus_astrochem?style=for-the-badge&label=Stable)
![Python Versions](https://img.shields.io/pypi/pyversions/nautilus_astrochem?style=for-the-badge&label=Python)

> Python CLI for the Nautilus gas-grain astrochemistry code.

[![](https://img.shields.io/badge/doc-Users-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/ "Documentation")

This package is part of the [Nautilus](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus) project.

It provides the `nautilus-astrochem` command, a front-end to the Fortran Nautilus code shipped by the
companion package [`nautilus-astrochem-code`](https://pypi.org/project/nautilus-astrochem-code),
plus plotting and post-processing helpers built on xarray.

## Installation

You can use classical tools like `pip` to install the package, in a virtual environment or system wide.
However, system wide installation, using pip, is not recommended, and virtual environments may make the use of the package
more difficult.

The recommended way to install `nautilus-astrochem` is to use the [`uv`](https://docs.astral.sh/uv/).
This tool allows managing python installation, environment and global installed tools easily.

After installing `uv`, you can install the package globally with:

```shell
uv tool install nautilus-astrochem@latest
```

`uv` will install the package in its own virtual environment, and make available the `nautilus-astrochem` command.
The binaries from the `nautilus-astrochem-code` package can also be made available.

> [!TIP]
> You can specify a version of the package to install as such: `uv tool install nautilus-astrochem@<version>`.
> `latest` will query PyPI for the latest version.

## Usage

Each command and subcommand has its own help message.

```shell
nautilus-astrochem --help            # show help
nautilus-astrochem run --help        # run a simulation
nautilus-astrochem run-rates --help  # compute reaction rates
nautilus-astrochem plot --help       # plot abundances / major reactions
nautilus-astrochem version           # Get version of the code
```

## Getting started

To get started with `nautilus-astrochem`, we offer a repository
[nautilus-doc](https://gitlab.in2p3.fr/LAB/astrochem-tools/nautilus-doc),
with scientific documentation and examples of use cases ready to run.
This repository is used to provide the [documentation website](https://lab.pages.in2p3.fr/astrochem-tools/nautilus-doc/),
where the rendered content of the documentation is available.

## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr.
