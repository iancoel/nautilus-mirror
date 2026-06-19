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

To get started with `nautilus-astrochem`, we offer a repository,
[nautilus-examples](https://gitlab.in2p3.fr/alexandre.mechineau/nautilus-examples),
with examples of use cases ready to run.
You get access to the companion website [nautilus-examples Web](https://nautilus-examples-1df2da.pages.in2p3.fr/),
where the content of the documentation is available.

## Installation

To install globally, you can use [`uv`](https://docs.astral.sh/uv/).

```shell
uv tool install --with-executables-from nautilus-astrochem-code nautilus-astrochem
```

## Usage

```shell
nautilus-astrochem run --help        # run a simulation
nautilus-astrochem run-rates --help  # compute reaction rates
nautilus-astrochem plot --help       # plot abundances / major reactions
nautilus-astrochem clean --help      # clean simulation intermediates
nautilus-astrochem init --help       # initialize a new simulation from default
nautilus-astrochem version           # Get version of the code
```

## Tab completion

Tab completion will only work if you have installed the `nautilus-astrochem` package, and it is available in your
`PATH`.
You can enable your venv, or use `uv tool install nautilus-astrochem`.

The CLI is implemented with [tyro](https://github.com/tyro-dev/tyro).
This library provides support for tab completion in several shells.
You can follow the instructions below extracted from
the [official documentation](https://brentyi.github.io/tyro/tab_completion/).
Refer to it for more details, in them, you will see `python 01_functions.py`, replace it by `nautilus-astrochem`.
All credits go to the authors of `tyro`.

### Fish

```shell
# (1) Create the completions directory if it doesn't exist.
mkdir -p ~/.config/fish/completions/

# (2) Write the completion script.
nautilus-astrochem --tyro-write-completion fish ~/.config/fish/completions/nautilus-astrochem.fish
```

### Zsh

```shell
# (1) Make directory for local completions.
mkdir -p ~/.zfunc

# (2) Write completion script.
nautilus-astrochem --tyro-write-completion zsh ~/.zfunc/_nautilus-astrochem
```

And if it’s not in your `.zshrc` already:

```shell
# (3) Add .zfunc to our function search path, then initialize completions.
# Ideally this should go in your .zshrc!
fpath+=~/.zfunc
autoload -Uz compinit && compinit
```

### Bash

```shell
# (1) Find and make completion directory.
completion_dir=${BASH_COMPLETION_USER_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion}/completions/
mkdir -p $completion_dir

# (2) Write completion scripts. The name of the completion script must match
# the name of the file.
nautilus-astrochem --tyro-write-completion bash ${completion_dir}/nautilus-astrochem
```

## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr
