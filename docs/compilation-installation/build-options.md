---
title: Edit build options
icon: lucide/toggle-right
---

## Available build options

/// info

See: https://mesonbuild.com/Builtin-options.html
///

### Python package

The following options are specific to the python package.

Should only be set in `pyproject.toml`

| Flags                             | Description               |
| --------------------------------- | ------------------------- |
| `-Dpython.allow_limited_api=true` | Enable limited python API |
| `-Denable_python=true`            | Enable python package     |

### Common flags

| Flags                                                                  | Description                                                                                 |
| ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| `--default-library=static`                                             | Build static library                                                                        |
| `--warnlevel={0, 1, 2, 3, everything}`                                 | [Configure warnings](https://mesonbuild.com/Builtin-options.html#details-for-warning_level) |
| `-Dbuildtype= {plain, debug,debugoptimized, release, minsize, custom}` | [Configure release type](https://mesonbuild.com/Builtin-options.html#details-for-buildtype) |

### Debug build

Set `-Dbuildtype=debugoptimized` to allow debugging.

| Flags           | Description              |
| --------------- | ------------------------ |
| `-Dverify=true` | Enforce check at runtime |

## Edit build options for the python package

If you need to edit build options, you can edit :lucide-file:`nautilus-astrochem-code/pyproject.toml`.

```toml title="pyproject.toml"
[tool.meson-python.args]
setup = [
  # Flags to support python package
  "-Dpython.allow_limited_api=true",
  "-Denable_python=true",
  "--default-library=static",
  # Optimization, verbosity
  "--warnlevel=0",
  "-Doptimization=3",
  # Only if debug needed: "plain", "debug", "debugoptimized", "release", "minsize", "custom"
  # "-Dbuildtype=debugoptimized",
  # "-Dverify=true"
]
```
