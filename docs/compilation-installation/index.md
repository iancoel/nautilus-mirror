---
icon: lucide/cog
---

# Compilation/ Installation

If you followed the instructions in the [Dependencies & Tools](../dependencies.md){ data-preview } section,
you are now ready to compile the project.

## Compiling and installing in the development environment

This following is sufficient to compile the project.

```markdown
$ uv sync
```

/// warning

If there is an issue about `meson` or `meson-python` not being found, you can seed the venv with the following commands:

```console
$ uv venv --clear && uv pip install meson-python uv-dynamic-versioning
$ uv sync
```
///

## Using the code outside of the development directory

### `uv tool install`

The easiest way to use the code is to install it with `uv tool install`.
You can choose to only install the Fortran code `nautilus-astrochem-code`.

/// tab | nautilus-astrochem

```console
$ uv tool install ./nautilus-astrochem
```
///

/// tab | nautilus-astrochem-code

```console
$ uv tool install ./nautilus-astrochem-code
```
///

/// warning

You may want to remove this version of the code after you're done.

/// tab | nautilus-astrochem

```console
$ uv tool uninstall nautilus-astrochem
```
///

/// tab | nautilus-astrochem-code

```console
$ uv tool uninstall nautilus-astrochem-code
```
///

///

/// info | Reinstall the latest official version of the code with:

/// tab | nautilus-astrochem

```console
$ uv tool install nautilus-astrochem@latest
```
///

/// tab | nautilus-astrochem-code

```console
$ uv tool install nautilus-astrochem-code@latest
```
///

///

### `uvx` with git branch

If you want to test you're code and ensure the proper version is used, you can use `uvx` with a git branch.

/// tab | :fontawesome-brands-gitlab: IN2P3

```console
$ uvx git+https://gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus.git@<your-branch>#subdirectory=nautilus-astrochem --help
```
///

/// tab | :fontawesome-brands-gitlab: IN2P3 - SSH

```console
$ uvx git+ssh://git@gitlab.in2p3.fr/LAB/astrochem-tools/pnautilus.git@<your-branch>#subdirectory=nautilus-astrochem --help
```
///

/// tab | :fontawesome-brands-gitlab: Framagit

```console
$ uvx git+ssh://git@framagit.org/Wakelam/nautilus.git@am/<your-branch>#subdirectory=nautilus-astrochem --help
```
///

/// question

Check the documentation of `uvx` to select the proper executable for `nautilus-astrochem-code`.
///

/// info

`uvx` will automatically install and use the code.
If the code was not updated, and you already called `uvx`, it will use the cached version, so you don't recompile the code unecessarily.
///
