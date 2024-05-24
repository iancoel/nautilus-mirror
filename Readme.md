# Nautilus gas-grain code for astrochemistry

## Prerequisites

To build Nautilus, the following tools are required:

* Git
* CMake
* Fortran compiler (we have tested only gfortran but others, like ifx, should work as well)

## CMake

### Quick Instructions to compile

To build Nautilus, we use a build system named [CMake](https://cmake.org/).

First, fetch the content of the [Nautilus]( https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus) git
repository, then create your directory that will allow you to properly build Nautilus.
Finally, you will be able to build and deploy your own build of Nautilus.

The first step can be done like that:

```shell
git clone https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus.git Nautilus
cd Nautilus ; mkdir build;cd build
```

At this point, you can customize the build settings like the compiler used, here `gfortran`.
You can also specify the kind of build, we offer the following defaults, `Debug`, `Release`

```shell
cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_Fortran_COMPILER=gfortran -DCMAKE_INSTALL_PREFIX=../bin ..
cmake --build .
```

Finally, you can deploy your binaries built:

```shell
cmake --install .
```

Moreover, you can build the documentation with the following command:

```shell
cmake --build . --target doc
```

`cmake --install .` is not strictly required, one can simply use (or copy) the generated executables in `build/src/` but
it is often useful to deploy to directory added to the PATH environment variable.

## Python scripts

To use the scripts, you need to install them with `pip` in your environment:

```shell
    pip install .
```

Quick recap to create a new environment and activate it:
```shell
python -m venv .venv
source activate .venv/bin/activate
```


### CMake crash course

For those not familiar with CMake, CMake is a tool that creates build projects for several platforms and tools thus
enables building Nautilus on several platforms or Integrated Desktop Environments (IDEs).
For example, one can create a Visual Studio project for windows or a Makefile project to use on OSX/Linux.
Compiling with CMake involves two steps: configuring a project and actually building the project.
The first step (configuring) normally needs to be done only once, typically the first time the project is retrieved from
its repository before it is built for the first time.
All the temporary build files are created in the build dir, nothing is placed in the repository directory.

CMake is publicly available and can be downloaded from [CMake's web page](https://cmake.org/download/) for windows, OSX
or Linux.

 | Operating System | What to do                                                                                                                                                                                                               |
 | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
 | Windows, OSX     | Install CMake by downloading and installing the relevant package from CMake's website. One can also use package managers (eg mac ports), but if you use such tools then you probably already know what and how to do it. |
 | Linux            | It is available on all distributions' package managers. If one wants to use the graphical interface, then it is probably available in a different package, eg cmake-gui on debian or fedora.                             |

## Compiling with Makefile.py script (deprecated)

The Nautilus project can be compiled using a python script even though it is advised to use the CMake way.

Please also look at the instructions in the pdf file in the `doc/manual` directory.
The following table outlines how to use the python script:

 | **Step**             | **Command**                                                                       |
 | -------------------- | --------------------------------------------------------------------------------- |
 | download source      | git clone https://forge.oasu.u-bordeaux.fr/LAB/astrochem-tools/pnautilus nautilus |
 | configure            | configure_nautilus.py                                                             |
 | create bin directory | mkdir bin                                                                         |
 | build                | cd src;./Makefile.py                                                              |
