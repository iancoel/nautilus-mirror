# Nautilus gas-grain code for astrochemistry

## Compile, install and use Nautilus

### Prerequisites

You will need 3 tools to be able to use Nautilus:

* Git
* uv
* Fortran compiler (**gfortran** *tested*)

To start, you need to fetch the latest version of nautilus using *git*.

```shell
git clone https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus.git Nautilus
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
      -DCMAKE_INSTALL_PREFIX=install
```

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

## Link to Nautilus documentation

[link](https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus/-/package_files/302/download)

Requests or questions can be sent to valentine.wakelam@u-bordeaux.fr