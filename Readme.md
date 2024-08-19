# Nautilus gas-grain code for astrochemistry

[![CMake](https://img.shields.io/badge/CMake-%23008FBA.svg?style=for-the-badge&logo=cmake&logoColor=white)](https://cmake.org/)
![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python>=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)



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

You will need 3 tools to be able to use Nautilus:

* Git
* uv
* Fortran compiler (**gfortran** *tested*)

To start, you need to fetch the latest version of nautilus using *git*.

```shell
git clone https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus.git Nautilus
cd Nautilus
```

> [!NOTE]
> The current directory will be referenced as **NAUTILUS_DIR**.
> You can get the complete path with:
>```shell
>pwd
>```
> In your `.bashrc`, you can use the content of the previous command such as:
>```bash
>export NAUTILUS_DIR=
>```

> [!NOTE]
> To allow to run scripts and to provide the tools needed to build nautilus,
> we make use of [`uv`](https://docs.astral.sh/uv/getting-started/installation/).
> Check their website for more details, but to install it, just run:
>

```shell
curl -LsSf https://astral.sh/uv/install.sh | sh
```

> [!NOTE]
> The virtual environment will be located at **$NAUTILUS_DIR**_/.venv_


Finally install the python package declared by nautilus:

```shell
uv sync --extra build-tools
source .venv/bin/activate
```

This will give you access to the post-processing scripts and the required build tools.

> [!NOTE]
> The python package declare extra dependencies grouped as `build-tools` providing tools used during the build.
> They are declared inside [pyproject.toml](pyproject.toml).

### Building Nautilus

To build Nautilus, we use a build system named [CMake](https://cmake.org/).
This tool is provided through the python dependencies installed during the previous step.

`CMake` is an out of source build system, ie the code source and the build files are not mixed through the use of a
build directory.

The following command will use `build` as the build directory.
The build type is set to `RelWithDebInfo`, this allows optimization of the code while maintaining debug information.
At this point, you can customize the build settings like the compiler used, here `gfortran`.
You can also specify the kind of build, we offer the following defaults, `Debug`, `Release`

```shell
cmake -B build \
      -G Ninja \
      -DCMAKE_BUILD_TYPE=RelWithDebInfo \
      -DCMAKE_Fortran_COMPILER=gfortran \
      -DCMAKE_Fortran_FLAGS=-ffree-line-length-0 \
      -DCMAKE_INSTALL_PREFIX=install
```
> [!NOTE]
> `-B build` set the build directory to `build`.

> [!NOTE]
> `-DCMAKE_INSTALL_PREFIX=` allow to set the path to where the files, *binaries*, will be installed.
> The path `install` will make the binaries available at **$NAUTILUS_DIR**_/install/bin/_.

> [!NOTE]
> Optionally, you could use `-DCMAKE_INSTALL_PREFIX=`**`~/.local`**

`CMake` is now ready to build Nautilus with the following command:

```shell
cmake --build build
```

**Optional :** You can deploy your binaries built:

```shell
cmake --install build
```

> [!NOTE]
> You can access the binaries inside your build directory *src* directory (**$NAUTILUS_DIR**/**build**/_src_).

### Bonus stage

At this point, we have our binaries available at **\$NAUTILUS_DIR**_/bin/_ (replace *$NAUTILUS_DIR* with the absolute
path used at `-DCMAKE_INSTALL_PREFIX=`).

Moreover, we have a python environment available at **$NAUTILUS_DIR**_/.venv_.

You can extend your `.bashrc` with the following extract to simplify the use of Nautilus (Fill the missing value for
`NAUTILUS_DIR`).

```bash
export NAUTILUS_DIR=

export PATH="$NAUTILUS_DIR/install/bin:$PATH"
alias enable_nautilus='source $NAUTILUS_DIR/.venv/bin/activate'
```

The alias `enable_nautilus` allow to quickly enable the created environment to post process outputs.

> [!NOTE]
> Your terminal need to be restarted to take into account the content previously added.

## Use Nautilus on the example

If you go inside `example_simulation`, you can now use your newly built version of nautilus.

Start by running nautilus to compute the time-dependent species abundances:

```shell
nautilus_code
nautilus_outputs
```

Then, you can post process the outputs of the simulation using the python scripts:

```shell
enable_nautilus # Use the alias previously defined.

nautilus-plot-abundances species=CO,H2O
```

## Contact

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr