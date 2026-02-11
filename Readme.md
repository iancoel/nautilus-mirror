# Nautilus gas-grain code for astrochemistry

[![CMake](https://img.shields.io/badge/CMake-%23008FBA.svg?style=for-the-badge&logo=cmake&logoColor=white)](https://cmake.org/)
![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python%3E=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)


Nautilus gas-grain code for astrochemistry.

[![IN2P3](https://img.shields.io/badge/IN2P3-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)
[![view - IN2P3 Doc](https://img.shields.io/badge/doc-Public-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/pnautilus "Go to live project documentation")
[![view - Documentation](https://img.shields.io/badge/Doc-2.0.1-blue?style=for-the-badge)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus/-/package_files/22892/download "Go to project public documentation")
[![Open in Dev Containers](https://img.shields.io/badge/Dev%20Containers-Open-green?style=for-the-badge&logo=linuxcontainers)](https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)
<!-- Reference badge devcontainer: https://code.visualstudio.com/docs/devcontainers/create-dev-container#_add-an-open-in-dev-container-badge -->


[![Framagit](https://img.shields.io/badge/Framagit-grey.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://framagit.org/Wakelam/nautilus)
[![view - Framagit Doc](https://img.shields.io/badge/doc-private-grey?style=for-the-badge)](https://wakelam.frama.io/nautilus "Go to private project documentation")

## Description

## Compile, install and use Nautilus

### Prerequisites

You will need three tools to be able to use Nautilus:

- [uv](https://docs.astral.sh/uv/getting-started/installation/)
- git
- fortran compiler (**gfortran** *tested*) (with the netcdf library for fortran available)
  - on Ubuntu, `sudo apt install gfortran libnetcdff-dev`
  - on MacOS, `brew install gcc netcdf-fortran`

To start, you need to fetch the latest version of Nautilus using *git*.

```shell
git clone https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus.git nautilus
cd nautilus
```

### Python package

If you only need to run the code, you can use this package directly.
Using `uvx` allows you to run the code directly from the pypi package, or from the git repository, or from a `local`
directory.
For git,you can specify the branch to use by adding `@branch_name`.

> [!NOTE]
> `uv` is configured to detect changes in the source code and automatically rebuild the binary.

### Manual compilation

To build the code manually, you can use `meson`, which is a build system generator.
It uses an out-of-source directory to isolate the compilation from the source code.

```shell
meson setup build # create a build directory
meson compile -C build # compile the code
```

The binary will be available at `build/src/`

You can install it as such:

```shell
meson setup build --reconfigure --prefix=$(pwd)/.local # or `~/.local`
meson install -C build
```

The binaries will then be available in `$(pwd)/.local/bin` or `~/.local/bin`.

> [!NOTE]
> You can enable some checks at runtime by providing the option `-Dverify=true` to `meson setup`.

> ```shell
> meson setup build --reconfigure -Dverify=true
> ```

## Use Nautilus on the example

If you go inside `example_simulation`, you can now use your newly built version of nautilus.

There are several ways to run the code:
There is m

```shell
cd example_simulation
uv run nautilus_code # Use nautilus from the current project.
../build/src/nautilus_code # use the binary compiled using meson.
../$(pwd)/.local/bin/nautilus_code # or ~/.local/bin/nautilus_code, use the installed version from meson.
uvx --from nautilus-astrochem nautilus_code # Use latest version from pypi.
uvx --from .. nautilus_code # Use the local directory.
uvx --from git+https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus.git nautilus_code # Use the git repository.
uvx --from git+ssh://git@framagit.org/Wakelam/nautilus.git nautilus_code # Use the git repository.
```

Start by running nautilus to compute the time-dependent species abundances:

```shell
uv run nautilus_code
```

## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr
