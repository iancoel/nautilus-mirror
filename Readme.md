# Nautilus gas-grain code for astrochemistry

[![Meson](https://img.shields.io/badge/Meson-%23007ACC.svg?style=for-the-badge&logo=meson&logoColor=white)](https://mesonbuild.com/)
![Fortran](https://img.shields.io/badge/Fortran-%23734F96.svg?style=for-the-badge&logo=fortran&logoColor=white)
![Python](https://img.shields.io/badge/python%3E=3.11-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)

Source repository for the Nautilus gas-grain astrochemistry code.

[![IN2P3](https://img.shields.io/badge/IN2P3%E2%A0%80%E2%A0%80%E2%A0%80-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)
[![view - IN2P3 Doc](https://img.shields.io/badge/doc-Public-green?style=for-the-badge)](https://lab.pages.in2p3.fr/astrochem-tools/pnautilus "Go to live project documentation")
[![view - Documentation](https://img.shields.io/badge/Doc-2.0.1-blue?style=for-the-badge)](https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus/-/package_files/22892/download "Go to project public documentation")
[![Open in Dev Containers](https://img.shields.io/badge/Dev%20Containers-Open-green?style=for-the-badge&logo=linuxcontainers)](https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus)

<!-- Reference badge devcontainer: https://code.visualstudio.com/docs/devcontainers/create-dev-container#_add-an-open-in-dev-container-badge -->

[![Framagit](https://img.shields.io/badge/Framagit-grey.svg?style=for-the-badge&logo=gitlab&logoColor=white)](https://framagit.org/Wakelam/nautilus)
[![view - Framagit Doc](https://img.shields.io/badge/doc-private-grey?style=for-the-badge)](https://wakelam.frama.io/nautilus "Go to private project documentation")

### Compilation

In the directory where the code is:

- If the code is not compiled yet or just to be sure:

    ```shell
    uv venv && uv pip install meson-python ninja # Editable build issues
    uv sync # install the virtual environment
    cd nautilus-astrochem-code # Go to the fortran src directory
    meson setup buildDir --reconfigure --wipe  -Dbuildtype=debugoptimized # or release
    meson compile -C buildDir # compile the code
    cd ..
    ```

    All the executable are now in `nautilus-astrochem-code/buildDir/src`, for example:
    `nautilus_code` is now available in `nautilus-astrochem-code/buildDir/src/nautilus_code`.

### Execution

Now, anywhere you want to run the code, you can simply:

- Run the code:
    ```shell
    <path to nautilus>/nautilus-astrochem-code/buildDir/src/nautilus_code
    ```
- Plot, (check user documentation for more details):
    ```shell
    nautilus-astrochem plot abundances --species CO H2O C+
    ```

### Execution - direnv

To be able to use the code, without specifying the path every time,
you can add the following to your `.envrc` file in your work directory:

```dotenv
# Set the path to the nautilus directory.
# Use absolute path, then you can just copy-paste the .envrc file everywhere you need.
export PATH_TO_NAUTILUS=$(expand_path <path to nautilus>)

# WARNING: This is the directory where the code is compiled.
# Adjust if not using the default.
export NAUTILUS_BUILD_DIR=$(expand_path $PATH_TO_NAUTILUS/nautilus-astrochem-code/buildDir)

# AUTO: Use the virtual environment from the nautilus directory.
export VIRTUAL_ENV=$(expand_path $PATH_TO_NAUTILUS/.venv)
if [[ -d "$VIRTUAL_ENV" ]]; then
  # catch case where user did not call uv sync, in this case do nothing
  layout python3
fi

# AUTO: Make the binary available in the path.
PATH_add $NAUTILUS_BUILD_DIR/src
```

If allowed, you can directly run the code with `nautilus_code`, `nautilus-astrochem run` and `nautilus-astrochem plot`.

## Usage

## How to compile and run the code

### Prerequisites

> [!note]
> Most of the command that you will need to use can be run through the use of `task`.
> It is an alternative to `make` and `makefile`.
>
> You can list all the available tasks by running `task -l`, or `task`.
> The tasks take care of which directory to be in, so no need to move to the correct one.
> They also specify the environment variables that are needed to run the code
> (no need to set them manually or use `direnv`).
>
> If you want to know more about a given task, add `--dry`, it will output the command that would be run
> (but not the environment variables or the selected directory).

### Compile the code

> [!note]
> Simply run `task dev:meson:compile` to trigger the compilation from anywhere in the project.
> You can skip directly to the [section about running the code](#run-your-newly-built-nautilus_code).

The compilation is done using the `meson` build system.
If you prefer to compile manually, you will need to set up a build directory then compile the code.
This is due to the fact that `meson` only support out-of-source builds
(compilation artifacts do not mix with the code).

As the code is split in two parts, go to the `nautilus-astrochem-code` directory :

```shell
cd nautilus-astrochem-code
```

Producing the binaries from the code is as easy as instructing `meson` to create a build directory, then compiling the
code.
We assume that `buildDir` is the name of the build directory.

```shell
meson setup buildDir --buildtype=debugoptimized
```

You can then compile the code by running the following command:

```shell
meson compile -C buildDir
```

> [!note]
> The `compile_commands.json` file is used by the IDEs to provide the necessary information to build the code.
> You can open it to check how each file is compiled.

### Run your newly built `nautilus_code`

Assuming that the compilation succeeded, you can now run the code on the `example_simulation` directory.

> [!note]
> As for the compilation, the following tasks take care of everything:
>
> - `task dev:nautilus_code`
> - `task dev:nautilus_rates`
>
> You can skip directly to the [section about post-processing](#post-processing)
>
> Moreover, the tasks take care of compiling the code, so you can just call them directly.

If you want to do things manually,
go back to the root directory of the project, then go to the example directory:

```shell
cd example_simulation
```

We offer two ways to run the code:

- With the CLI, using a special environment variable, you will be able to use `nautilus-astrochem` to run and plots.
- Without the CLI, you will run the code using the binary directly, then use `nautilus-astrochem` to plot.

In both cases, when needing to call the python script `nautilus-astrochem`, to ensure we use the one provided by our
code and not one installed elsewhere, we will use the `uv run nautilus-astrochem` command.
This command will automatically activate the virtual environment before running the specified command.

This allows us to not have to worry about activating the virtual environment before running the code.

#### Manually enabling the virtual environment

If you want to enable the virtual environment, instruct `uv` to create it:

```shell
uv venv && uv pip install meson meson-python uv-dynamic-versioning
uv sync
```

Then, apply the proper `source .venv/bin/activate` command-like to your shell.
Now, you can call `nautilus-astrochem` without the `uv run` part.

If your editor allows selecting the virtual environment, you may skip the `source` command.

#### With the CLI

The goal is to ensure that `nautilus-astrochem run/run-rates` uses the binary built in the
`nautilus-astrochem-code/buildDir` directory.
To do so, we made it possible when developing the code, to add the path to where the code is built.

```shell
NAUTILUS_BUILD_DIR=../nautilus-astrochem-code/buildDir uv run nautilus-astrochem run
NAUTILUS_BUILD_DIR=../nautilus-astrochem-code/buildDir uv run nautilus-astrochem run-rates
```

> [!note]
> If you are using `direnv`, the environment variable will be automatically set for you.
>
> ```shell
> uv run nautilus-astrochem run
> uv run nautilus-astrochem run-rates
> ```

#### Without the CLI

Preserving the old ways, you can run the code by running the following commands:

```shell
../nautilus-astrochem-code/buildDir/src/nautilus_code
../nautilus-astrochem-code/buildDir/src/nautilus_rates_netcdf
```

### Post-processing

To post-process the output of the code, you can use the `nautilus-astrochem plot` command.
As before, if you're sure that you have enabled the virtual environment, you can strip the `uv run` part.

```shell
uv run nautilus-astrochem plot abundances --species CO H2O C+
uv run nautilus-astrochem plot reactions --species CO
```

## Isolated validation

If you want to run code using the git repository as your source of truth, you can do it as such:

```shell
uvx git+ssh://git@framagit.org/Wakelam/nautilus.git@am/wip#subdirectory=nautilus-astrochem
```

You can also easily install the code globally, using the following command:

```shell
uv tool install git+ssh://git@framagit.org/Wakelam/nautilus.git@am/wip#subdirectory=nautilus-astrochem
```
