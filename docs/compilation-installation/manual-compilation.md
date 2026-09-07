---
title: Manual compilation
icon: lucide/hand
---

The two main cases for manual compilation are:

- Validating that the code builds properly, ie solving compilation issues.
- Building the code to get the executable.

## Compiling

### Using `task`

```console exec="1" source="console"
$ export TASK_DRY=1  # markdown-exec: hide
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

```console
$ meson setup buildDir --buildtype=debugoptimized
```
///

/// tab | reconfigure

If the build directory already exists, add the `--reconfigure` flag.

```console
$ meson setup buildDir --reconfigure --buildtype=release
```
///

#### Compile the code

```console
$ meson compile -C buildDir
```

## Successful compilation

If the compilation succeeds, you should have a directory containing at least the following files:

```{ .tree .no-copy}
buildDir/
  compile_commands.json
  src/
    nautilus_code
    nautilus_rates_netcdf
  subprojects/
    opkd/
```

See the [usage section](../usage.md#usage_manual){ data-preview } for more information.

/// tip

You could execute those binaries directly, but the next section will show you how to sideload them.
This will instruct the Python scripts `nautilus_code` and `nautilus_rates` to use your executables.
///
