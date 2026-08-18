---
title: Manual compilation
icon: lucide/hand
---

The two main cases for manual compilation are:

- Validating that the code builds properly
- Building the code to get the executable.

## Compiling

### Using `task`

```console
$ task dev:meson:compile # (1)!
```

1. Add `--dry` to preview the commands.

### Using `meson`

/// warning

The python package will not use the binary that you compile manually.
///

`meson` is an out of source build system.

The goal is to set up `buildDir` as the build directory.

```console
$ cd nautilus-astrochem-code
```

#### Set up the build directory

/// tab | setup

```console { .no-copy }
$ meson setup buildDir --buildtype=debugoptimized
```
///

/// tab | reconfigure

If the build directory already exists, add the `--reconfigure` flag.

```console { .no-copy }
$ meson setup buildDir --reconfigure --buildtype=release
```
///

#### Compile the code

```console { .no-copy }
$ meson compile -C buildDir
```

#### Run the code

/// success

The executable is in `buildDir/src/nautilus_code`.
///
