### Introduction

On Windows, MEDCOUPLING can be built from its sources:

- either with Visual C++ compiler;
- or using a cross-compilation based on MSYS2, which provides a GCC compilation environment. The generated binaries can then be used directly under Windows.

The first approach is fully supported by SAT. The second is currently being implemented.

In this short technical note, we describe how to use the MSYS2 based approach.

### Installing MSYS2

To install MSYS2, go to https://www.msys2.org  and download the executable program ``msys2-x86_64-YYYYMMDD.exe``.

Double click on the downloaded executable to start the installation.

Caution: it is highly recommended to install MSYS2 in a directory which path name does not contain special characters or spaces.

There are two main approaches in MSYS2 for cross-compiling on Windows.
Both approaches are MinGW64 and UCRT and are currently maintained by the MSYS2 community.

These two approaches use two variants of the C standard library on Windows. 
MINGW64 uses the Microsoft Visual C++ Runtime (msvcrt) whereas  UCRT64 uses the Universal C Runtime (ucrt) libraries.

In this document, we focus on UCRT64.

To use UCRT64 as default, we will edit the ``msys2.ini`` configuration file at the root of the MSYS2 installation, and
set ``MSYSTEM`` variable to ``UCRT64``.

```shell
#MSYS=winsymlinks:nativestrict
#MSYS=error_start:mingw64/bin/qtcreator.exe|-debug|<process-id>
#CHERE_INVOKING=1
#MSYS2_PATH_TYPE=inherit
MSYSTEM=UCRT64
```

Then, double-click on the ``msys2.exe`` program to launch a terminal.

### Installing MEDCOUPLING prerequisites with pacman

Originally developed for the Arch Linux distribution, ``pacman`` is the official MSYS2 package management tool.

Using ``pacman`` is fairly simple. To install a package, simply go to the https://packages.msys2.org page, which lists all the available
packages available, then using the ``pacman`` command, type:

```shell
  # update
  pacman -Suy
  # install package
  pacman -S <package name>
```

Download this bash script [medcoupling-prerequisites-installer.sh](https://github.com/SalomePlatform/.github/wiki/src/scripts/medcoupling-prerequisites-installer.sh) and run the following command to install the system prerequisites:

```shell

chmod u+x medcoupling-prerequisites-installer.sh
./medcoupling-prerequisites-installer.sh
```

Once the installation is completed, you can then start compiling MEDCOUPLING as follows:

```shell

export WORKSPACE_ROOT_DIR=$PWD/workspace
mkdir $WORKSPACE_ROOT_DIR
cd $WORKSPACE_ROOT_DIR
git clone https://github.com/SalomePlatform/medcoupling.git
git clone https://github.com/SalomePlatform/configuration.git
export CONFIGURATION_ROOT_DIR=$WORKSPACE_ROOT_DIR/configuration
mkdir build
cd build

# Generate Ninja compilation files (note that we switch off documentation -  some additional work is required for Sphinx.
cmake -G "Ninja" -DMEDCOUPLING_MICROMED=ON -DMEDCOUPLING_BUILD_DOC=OFF -DMEDCOUPLING_ENABLE_PYTHON=ON -DMEDCOUPLING_ENABLE_RENUMBER=ON -DMEDCOUPLING_ENABLE_PARTITIONER=ON -DMEDCOUPLING_PARTITIONER_METIS=ON -DMEDCOUPLING_PARTITIONER_SCOTCH=OFF -DMEDCOUPLING_USE_64BIT_IDS=ON -DMEDCOUPLING_BUILD_TESTS=ON -DBOOST_ROOT_DIR=/ucrt64 -DMETIS_ROOT_DIR=/ucrt64 -DCPPUNIT_LIBRARIES=/ucrt64/lib/libcppunit.dll.a -DCMAKE_BUILD_TYPE=Release  -DCMAKE_INSTALL_PREFIX=$WORKSPACE_ROOT_DIR/mingw-w64-ucrt-x86_64-medcoupling $WORKSPACE_ROOT_DIR/medcoupling 

# Build MEDCOUPLING
cmake --build .

# Install MEDCOUPLING
cmake --install .

```

Check that ``mingw-w64-ucrt-x86_64-medcoupling`` is created and contains all relevant MEDCOUPLING libraries.

### Validation on MSYS2

MEDCOUPLING implements a series of non regression tests. In order to validate the installation procedure, these can be run as follows:

```shell
 export PYTHONLEGACYWINDOWSDLLLOADING=1
 export MEDCOUPLING_ROOT_DIR=$WORKSPACE_ROOT_DIR/mingw-w64-ucrt-x86_64-medcoupling
 export PATH=$MEDCOUPLING_ROOT_DIR/lib:$PATH
 export PYTHON_VERSION=$(python -c 'import sysconfig; print(sysconfig.get_python_version())')
 export PYTHONPATH=$MEDCOUPLING_ROOT_DIR/lib/python${PYTHON_VERSION}/site-packages
 export PYTHONPATH=$MEDCOUPLING_ROOT_DIR/lib:$PYTHONPATH
  cd $MEDCOUPLING_ROOT_DIR/tests
 ctest .

```

### Testing on Windows

To test the compilation, on Windows, assuming that MSYS2 was installed on ``C:\msys64``, launch a ``CMD`` terminal and run the following command lines:

```shell
REM Expose MSYS/UCRT DLL to Windows
set PATH=C:\msys64\ucrt64\bin;%PATH%

REM define the location of MEDCOUPLING
set MEDCOUPLING_ROOT_DIR=C:\msys64\home\%USERNAME%\workspace\mingw-w64-ucrt-x86_64-medcoupling

REM Expand PATH
set PATH=%MEDCOUPLING_ROOT_DIR%\bin;%MEDCOUPLING_ROOT_DIR%\lib;%PATH%

REM Expand PYTHONPATH
set PYTHONPATH=%MEDCOUPLING_ROOT_DIR%\lib\python

REM Use the Python legacy approach
set PYTHONLEGACYWINDOWSDLLLOADING=1

```

Then, run:

```shell
cd  %MEDCOUPLING_ROOT_DIR%\tests
ctest .
```

### Packaging MEDCOUPLING

To package MEDCOUPLING, simply embed all libraries and copy Python DLL, PYD and executables:

```shell
for f in $(find $MEDCOUPLING_ROOT_DIR -type f  \( -iname \*.dll -o -iname \*.exe -o -iname \*.pyd \)) ; do ldd $f |grep ucrt64|cut -d' ' -f3 |xargs -I {} cp {} $MEDCOUPLING_ROOT_DIR/lib; done

cd $WORKSPACE_ROOT_DIR
 zip -qr mingw-w64-ucrt-x86_64-medcoupling.zip mingw-w64-ucrt-x86_64-medcoupling
```
