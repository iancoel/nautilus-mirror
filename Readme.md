# Nautilus gas-grain code for astrochemistry

## Compiling (building) prerequisites
To build nautilus the following tools are required:
* Git 
* CMake or Python3
* Fortran compiler (we have tested only gfortran but others should work as well)

## Compiling - Quick Instructions
It is advised to compile Nautilus using CMake following the instructions in this section.
There is an alternative option to use a python script which is described in the next section.

**Step**                     | **Command**
----                         | ----
download source              | git clone https://framagit.org/Wakelam/nautilus.git Nautilus
create build dir             | cd Nautilus ; mkdir build;cd build
configure cmake build system | cmake ../
build                        | make -j5 
install binaries             | make install

installation is not strictly required, one can simply use (or copy) the generated executables in build/src/ but it is often useful to make install, eg to a home bin directory.  
one can use either `cmake` for an automated command line tool, `ccmake` for a command line graphical tool or `cmake-gui` for a graphical tool.
One can choose between `Release` or `Debug` builds or set the desired installation path, eg:

    cmake -DCMAKE_BUILD_TYPE=Debug -DCMAKE_INSTALL_PREFIX=/home/pattakosn

Alternatively one can also have two build directories, one for each build type, eg:

    mkdir build_release
    cd build_release
    cmake ..
    cd ..
    mkdir build_debug
    cd build_debug
    cmake -DCMAKE_BUILD_TYPE=Debug ..

### CMake crash course
For those not familiar with CMake, CMake is a tool that creates build projects for several platforms and tools thus enables building Nautilus on several platforms or Integrated Desktop Environments (IDEs).
For example one can create a Visual Studio project for windows or a Makefile project to use on OSX/Linux.
Compiling with CMake involves two steps: configuring a project and actually building the project.
The first step (configuring) normally needs to be done only once, typically the first time the project is retreived from its repository before it is build for the first time.
All the temporary build files are created in the build dir, nothing is placed in the repository directory.

CMake is publically available and can be downloaded from [CMake's web page](https://cmake.org/download/) for windows, OSX or Linux. 

Operating System     | What to do
---------------------|--------------
Windows, OSX         | Install CMake by downloading and installing the relevant package from CMake's website. One can also use package managers (eg mac ports), but if you use such tools then you probably already know what and how to do it.
Linux                | It is available on all distributions' package managers. If one wants to use the graphical interface, then it is probably available in a different package, eg cmake-gui on debian or fedora.


## Compiling with Makefile.py script
The Nautilus project can be compiled using a python script even though it is advised to use the CMake way.
Please also look at the instructions in the pdf file in the /DOC directory. 
The following table outlines how to use the python script:

**Step**                     | **Command**
----                         | ----
download source              | git clone https://framagit.org/Wakelam/nautilus.git nautilus
configure                    | configure_nautilus.py
create bin directory         | mkdir bin
build                        | cd src;./Makefile.py
