---
title: Project venv
icon: fontawesome/brands/python
---

In any case, the project is setup such as the code is compiled and installed in the virtual environment.

As both python package are install in editable mode, calling any script that we provide trigger the compilation of the project if necessary.

## Setting up the virtual environment

The following is sufficient to compile the project and get the Python interface available.

```markdown
$ uv sync
```

/// warning

If there is an issue about `meson` or `meson-python` not being found, you can seed the venv with the following commands:

```{ .console .no-copy }
× Failed to build `nautilus-astrochem-code @ file://./nautilus-astrochem-code`
├─▶ The build backend returned an error
╰─▶ Call to `mesonpy.prepare_metadata_for_build_editable` failed (exit status: 1)

  [stderr]
  Traceback (most recent call last):
    File "<string>", line 8, in <module>
      import mesonpy as backend
  ModuleNotFoundError: No module named 'mesonpy'
```

```console
$ uv venv --clear && uv pip install meson-python ninja uv-dynamic-versioning
$ uv sync
```
///

---

## Activating the virtual environment

/// info | Using the virtual environment

/// tab | direnv

If you set up `direnv` properly:

```console
$ direnv allow
```

/// tip
Opening a new shell may be necessary as the environment is not sourced automatically if not existing.
///

///

/// tab | `activate`

Source the proper activation script:

```console
$ source .venv/bin/activate
```
///

///

You can check that the virtual environment is activated by running:

```console
$ which nautilus-astrochem # (edited to show relative path)
.venv/bin/nautilus-astrochem
```

/// success

If the virtual environment is activated, the following should be available:

- :lucide-file-terminal: `nautilus-astrochem`
- :lucide-file-terminal: `nautilus-astrochem-code`
- :lucide-file-terminal: `nautilus_code`
- :lucide-file-terminal: `nautilus_rates`

You also have access to following useful tools:

- :lucide-file-terminal: `meson`
- :lucide-file-terminal: `ninja`
- :lucide-file-terminal: `jupyter`, `jupyter-lab`
- :lucide-file-terminal: `basedpyright`, `basedpyright-langserver`
- :lucide-file-terminal: `zensical`
///

---

## Compilation errors

The following configuration is applied and is set so that build are verbose:

```{.dotenv title=".envrc" .no-copy}
export MESONPY_EDITABLE_VERBOSE=1
```

/// details-example | Example of a compilation error

```console {.no-copy}
$ uv sync
Resolved 170 packages in 1ms
  × Failed to build `nautilus-astrochem-code @ file://./nautilus-astrochem-code`
  ├─▶ The build backend returned an error
  ╰─▶ Call to `mesonpy.build_editable` failed (exit status: 1)

      [stdout]
      + meson setup --reconfigure ./nautilus-astrochem-code ./nautilus-astrochem-code/build/cp313
      -Dbuildtype=release -Db_ndebug=if-release -Db_vscrt=md -Dpython.allow_limited_api=true -Denable_python=true --default-library=static --warnlevel=0 -Dbuildtype=release
      --native-file=./nautilus-astrochem-code/build/cp313/meson-python-native-file.ini
      Cleaning... 0 files.
      The Meson build system
      Version: 1.12.0
      Source dir: ./nautilus-astrochem-code
      Build dir: ./nautilus-astrochem-code/build/cp313
      Build type: native build
      Project name: Nautilus
      Project version: 2.0.2.dev176+608eaefc
      Fortran compiler for the host machine: gfortran (gcc 15.2.0 "GNU Fortran (Ubuntu 15.2.0-16ubuntu1) 15.2.0")
      Fortran linker for the host machine: gfortran ld.bfd 2.46
      C compiler for the host machine: cc (gcc 15.2.0 "cc (Ubuntu 15.2.0-16ubuntu1) 15.2.0")
      C linker for the host machine: cc ld.bfd 2.46
      Host machine cpu family: x86_64
      Host machine cpu: x86_64
      Compiler for Fortran supports arguments -ffree-line-length-0: YES (cached)

      Executing subproject opkd for machine: host

      opkd| Project name: opkd
      opkd| Project version: latest
      opkd| Fortran compiler for the host machine: gfortran (gcc 15.2.0 "GNU Fortran (Ubuntu 15.2.0-16ubuntu1) 15.2.0")
      opkd| Fortran linker for the host machine: gfortran ld.bfd 2.46
      opkd| Found pkg-config: YES (/usr/bin/pkg-config) 2.5.1
      opkd| Did not find CMake 'cmake'
      opkd| Found CMake: NO
      opkd| Run-time dependency openblas found: NO  (tried pkg-config and cmake)
      opkd| Run-time dependency flexiblas found: NO  (tried pkg-config and cmake)
      opkd| Dependency mkl-dynamic-lp64-seq for host machine found: YES 2026.1 (cached)
      opkd| Build targets in project: 1
      opkd| Subproject opkd finished.

      Program python found: YES (./.venv/bin/python3)
      Program git found: YES (/usr/bin/git)
      Configuring git_infos_templated.f90 using configuration
      Dependency netcdf for host machine found: YES 4.6.2 (cached)
      Build targets in project: 9

      opkd latest

        opkd
          Using BLAS: YES 2026.1

      Nautilus 2.0.2.dev176+608eaefc

        Python packaging
          binaries installed to   : /usr/local/lib/python3.13/site-packages/nautilus_astrochem_code/binaries

        Subprojects (for host machine)
          opkd                    : YES

        User defined options
          Native files            : ./nautilus-astrochem-code/build/cp313/meson-python-native-file.ini
          b_ndebug                : if-release
          b_vscrt                 : md
          buildtype               : release
          default_library         : static
          enable_ascii_binaries   : false
          enable_doxygen          : false
          enable_python           : true
          optimization            : 3
          python.allow_limited_api: true
          warning_level           : 0

      Found ninja-1.13.0.git.kitware.jobserver-pipe-1 at ./.venv/bin/ninja
      + ./.venv/bin/ninja
      [1/13] Scanning target git_infos for modules
      [2/13] Generating dynamic dependency information for target nautilus_rates_netcdf
      [3/14] Generating dynamic dependency information for target nautilus_core
      [4/17] Generating dynamic dependency information for target nautilus_code
      [5/18] Generating dynamic dependency information for target nautilus_impl_io
      [6/20] Generating dynamic dependency information for target nautilus_rates
      [7/21] Generating dynamic dependency information for target git_infos
      [8/21] Generating dynamic dependency information for target nautilus_io
      [9/23] Compiling Fortran object src/git_infos/libgit_infos.a.p/meson-generated_.._git_infos_templated.f90.o
      FAILED: [code=1] src/git_infos/libgit_infos.a.p/meson-generated_.._git_infos_templated.f90.o src/git_infos/libgit_infos.a.p/git_infos.mod
      gfortran -Isrc/git_infos/libgit_infos.a.p -Isrc/git_infos -I../../src/git_infos -flto=auto -fdiagnostics-color=always -DNDEBUG -D_FILE_OFFSET_BITS=64 -O3 -ffree-line-length-0 -fimplicit-none -fPIC -Jsrc/git_infos/libgit_infos.a.p -o
      src/git_infos/libgit_infos.a.p/meson-generated_.._git_infos_templated.f90.o -c src/git_infos/git_infos_templated.f90
      f951: Error: Unexpected end of file in ‘src/git_infos/git_infos_templated.f90’
      ninja: build stopped: subcommand failed.


hint: Build failures usually indicate a problem with the package or the build environment
```

`end module git_infos` was indeed commented, as such missing
///

See [manual compilation](./manual-compilation.md){ data-preview } to be able to invoke the build tools manually.
