---
title: Dependencies & Tools
icon: lucide/toolbox
---

To work on `nautilus` you need multiple tools and libraries.
Obviously, you need a `fortran` compiler, but you also need Python.

This page aims to present the tools and libraries that you may use.
Not all are obligatory, but they aim to standardize the development of the code.

/// tip

For more information about the tools, follow the links available below.

The official documentation of each tool will offer up-to-date information on how to install and use them.
///

/// tip

Sections prefixed with :lucide-bookmark: may be required for both development and usage of the code.
///

## Required

---

### :lucide-bookmark: `gfortran`, `netcdf-fortran`

/// abstract

Those are the dependencies that are required to compile the code.
They are required when:

- Developing the code
- When using `uv tool install` or `uvx` with a local or git repository
    Also, when there is no wheel available for your system (or if you force the use from source)
///

Fortran compiler (**gfortran** *tested*), with the netcdf library for fortran available.

/// tab | :material-apple: brew

```console
$ brew install gcc netcdf-fortran
```
///

/// tab | :material-apple: port

```console
$ sudo port install gcc14 netcdf-fortran
```
///

/// tab | :material-linux: apt

```console
$ sudo apt install gfortran libnetcdff-dev
```
///

---

### :lucide-bookmark: [`uv`](https://docs.astral.sh/uv/getting-started/installation/)

/// abstract

This tool is used during development but also to run the code.
///

To manage the python dependencies.
`uv` can install Python, manage virtual environments and install python tools.
It also provides `uvx`, allowing to invoke a tool without installing it.

/// tab | :material-apple: brew

```console
$ brew install uv
```
///

/// tab | :material-apple: port

```console
$ sudo port install uv
```
///

/// tab | :material-apple: :material-linux: Standalone

```console
$ curl -LsSf https://astral.sh/uv/install.sh | sh
```
///

/// tip

Follow [shell autocompletion for uv](https://docs.astral.sh/uv/getting-started/installation/#shell-autocompletion) for a better experience.
///

---

### `git`

Git to fetch the code.

/// tab | :material-apple: brew

```console
$ brew install git
```
///

/// tab | :material-apple: port

```console
$ sudo port install git
```
///

/// tab | :material-linux: apt

```console
$ sudo apt install git
```
///

---

### [task](https://taskfile.dev/)

Makefile alternative to run predefined tasks (quality of life).
This allows documenting the useful command that this project may use and to run them easily.

/// tab | :material-apple: brew

```console
$ brew install go-task/tap/go-task
```
///

/// tab | :material-apple: port

```console
$ sudo port install go-task
```
///

/// tab | :material-apple: :material-linux: Standalone

```console
$ uv tool install go-task-bin
```
///

/// tip

Follow [setup completions for task](https://taskfile.dev/docs/installation#setup-completions) for a better experience.
///

/// details-info | Get started with `task`

Try to run the following command to see the available tasks:

```console
$ task --list
```

You can serve this documentation locally with the following command:

```console exec="1" source="console"
$ export TASK_DRY=1  # markdown-exec: hide
$ task docs:serve
```
///

/// details-info | Dry run

Add `--dry` to see the command that would be run.
///

---

### [direnv](https://direnv.net/)

Allows your shell to automatically apply the content of the `.envrc` file when entering the directory of this project.
This allows us to auto activate the python virtual environment if existing, or increase the verbosity of the build process.

/// tab | :material-apple: brew

```console
$ brew install direnv
```
///

/// tab | :material-apple: port

```console
$ sudo port install direnv
```
///

/// tab | :material-linux: apt

```console
$ sudo apt install direnv
```
///

/// tip

Follow https://direnv.net/docs/hook.html, to hook `direnv` to your shell.
///

/// details-tip | Allow `direnv` for `nautilus` directory

Run `direnv allow`, after reviewing the content of the `.envrc` file.
///

/// details-success | `.venv` activation

With `direnv`, entering the directory will automatically load the environment variables and enable the python virtual environment (if
`.venv`
exists).
///

---

## Optional

---

### [`prek`](https://prek.j178.dev/)

Allow running multiple tools, referenced as hooks, on the code at will or before committing.

/// tab | :material-apple: brew

```console
$ brew install prek
```
///

/// tab | :material-apple: port

```console
$ sudo port install prek
```
///

/// tab | :material-apple: :material-linux: Standalone

```console
$ uv tool install prek
```
///

/// tip

Follow [shell completion for prek](https://prek.j178.dev/installation/#shell-completion) for a better experience.
///

/// details-info | Run hooks on demand

You can run `prek` on your staged files with the following command:

```console
$ prek run
```

See: [prek documentation](https://prek.j178.dev/quickstart/#2-run-hooks-on-demand)
///

/// details-info | Run the hooks every time you commit

You can run `prek` on your staged files with the following command:

```console
$ prek install
```

See: [prek documentation](https://prek.j178.dev/quickstart/#3-wire-hooks-into-git-automatically)
///

---

### [tectonic](https://tectonic-typesetting.github.io/)

self-contained TeX/LaTeX engine, used for the LaTeX documentation.

/// tab | :material-apple: brew

```console
$ brew install tectonic
```
///

/// tab | :material-apple: port

```console
$ sudo port install tectonic
```
///

/// tab | :material-apple: :material-linux: Standalone

```console
$ curl --proto '=https' --tlsv1.2 -fsSL https://drop-sh.fullyjustified.net |sh
```
///

---

### :lucide-test-tube: [Pixi](https://pixi.prefix.dev/latest/)

/// warning

This is an experimental feature.
///

If you’re on a cluster, or you prefer to use `conda`-like packages, you may want to use `pixi` to install the dependencies.

/// info

See the official documentation for more information.
///
