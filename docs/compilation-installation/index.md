---
icon: lucide/cog
---

# Compilation / Installation

If you followed the instructions in the [Dependencies & Tools](../dependencies.md){ data-preview } section,
you are now ready to compile the project.

The following sections will offer you different ways to compile the project.

- [Project venv](./venv.md){ data-preview }: recommended for development, local testing
- [Manual compilation](./manual-compilation.md){ data-preview }: more control over the compilation process
- [installation](./installation.md){ data-preview }: recommended for external use

/// info

By following [build options](./build-options.md){ data-preview }, you can customize the compilation process.

This can be done by editing `nautilus-astrochem-code/pyproject.toml`, or in case of manual compilation,
by passing the corresponding arguments when calling `meson setup`.
///

/// danger | :lucide-test-tube: Sideloading

To allow developer to execute the binaries manually compiled using meson,
`nautilus-astrochem-code` have a feature referenced as **sideloading**.

Calling `nautilus_code` or `nautilus_rates` provided by the python package,
and setting the environment variable `NAUTILUS_ASTROCHEM_BUILD_DIR`
to the build directory, will use the user-executable.
///
