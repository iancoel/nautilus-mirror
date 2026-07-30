# Manual compilation

The two main cases for manaul compilation are:

- Validating that the code builds properly
- Building the code to get the executable.

## Compiling

`meson` is an out of source build system.

/// note

The following `task` will compile the code.

```console exec="on" source="console"
$ task dev:meson:compile --dry
```

```console
$ task dev:meson:compile
```

///

```console
$ cd nautilus-astrochem-code
$
```

```console
$ meson compile -C buildDir
```
