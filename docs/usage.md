---
title: Usage
icon: lucide/play
---

## Default usage

### :fontawesome-brands-python: Project venv

If you are inside the project directory or its subdirectories, the venv should be activated.

You can go into the example directory and run:

```console
$ cd example_simulation
$ nautilus-astrochem run # (1)!
```

1. Or, `run-rates`, `plot`, ...,
    See help.

### :lucide-square-terminal: Local installation

If you have installed the package locally, you do not need to enable any venv, it should be in your path.
From any directory on your machine:

```console
$ nautilus-astrochem
```

---

## :lucide-test-tube: Sideload binary from manual compilation {id="usage_manual"}

/// danger

This feature is only available for development purposes and is not recommended for production use.
///

/// abstract

As you see, for both method (project venv or local installation), never called `nautilus-astrochem-code`, `nautilus_code` nor
`nautilus_rates`.

Indeed, `nautilus-astrochem` exposes `run` and `run-rates` as subcommands to provide them properly.

As such the user, does not need to install manually the `nautilus-astrochem-code` package,
nor expose its binaries when using `uv tool install`.
///

`nautilus-astrochem-code` define two main entrypoints:

- `nautilus_code`
- `nautilus_rates`

Both have the same name as the binary built by the Fortran code, but they are only Python scripts that take care of calling the binary.
When invoked, (also true for nautilus-astrochem), if the Fortran code was updated, the package is recompiled transparently.

**The goal here is to force the Python scripts to use the binary from our build directory.**

---

### Invoking `nautilus_code` or `nautilus_rates`

The entrypoints of the `nautilus-astrochem-code` package allow sideloading their binary counterpart.

When calling `nautilus_code` or `nautilus_rates`, setting `NAUTILUS_ASTROCHEM_BUILD_DIR` to the path of your build directory
will force the Python scripts to use the binary from this directory.

```console
$ NAUTILUS_ASTROCHEM_BUILD_DIR=../nautilus-astrochem-code/buildDir nautilus_code
```

The rest of the post processing can be done with `nautilus-astrochem`.

/// details-tip

---

Any installation of `nautilus-astrochem-code` will allow sideloading the binaries.

ie, the following usage is valid:

/// tab | global

```console
$ uv tool install nautilus-astrochem-code

$ NAUTILUS_ASTROCHEM_BUILD_DIR=/path/to/nautilus/nautilus-astrochem-code/buildDir nautilus_code
```
///

/// tab | instantiated

```console
$ NAUTILUS_ASTROCHEM_BUILD_DIR=/path/to/nautilus/nautilus-astrochem-code/buildDir uvx nautilus-astrochem-code
```
///

/// warning

If the `nautilus-astrochem-code` Python package or the fortran binary interface is modified to add features or new behavior,
things may break.
But we expect this package to be stable enough to be used in production.
///

///
