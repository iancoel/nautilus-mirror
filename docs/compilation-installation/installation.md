---
title: Local installation
icon: lucide/square-terminal
---

To use the code outside of the development directory, you can install your local version of the code using `uv`.

## `uv tool install`

The easiest way to use the code is to install it with `uv tool install`.
You can choose to only install the Fortran code by installing `nautilus-astrochem-code`.
`nautilus-astrochem` will install the Fortran code automatically.

/// warning

This will replace any version of the code already installed.
///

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

/// details-danger | Sideloading support (Only for development)

To support sideloading, you need to expose the binaries from `nautilus-astrochem-code`:

```console
$ uv tool install --with-executables-from nautilus-astrochem-code ./nautilus-astrochem-code
```
///

/// tip | Remove development version

You may want to remove this version of the code after you're done.

```console
$ uv tool uninstall nautilus-astrochem
```
///

/// tip | Reinstall the latest official version of the code with:

```console
$ uv tool install nautilus-astrochem@latest
```
///

## `uvx` with git branch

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
If the code was not updated, and you already called `uvx`, it will use the cached version, so you don't recompile the code unnecessarily.
///
