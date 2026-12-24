## How to compile SALOME with SAT ?
Building and compiling SALOME is made more convenient with the SALOME  Tool (SAT). SAT, developed in Python, offers a universal and unified  solution to prepare, compile, and package the various components  of SALOME.



Currently, the following Linux, macOS and Windows distributions are supported.

<center>
    <table border=1>
        <thead>
            <tr>
                <th scope="col">Operating system</th>
                <th scope="col">Distribution</th>
                <th scope="col">Version</th>
                <th scope="col">SALOME Identifier</th>
            </tr>
        </thead>
        <body>
            <tr>
                <td rowspan=4>Linux</td>
        <td>Debian</td><td>9, 10, 11, 12, 13</td><td>DB09, DB10, DB11, DB12, DB13</td>
       </tr>
       <tr>
         <td>Ubuntu</td><td>22.04, 24.04, 26.04</td><td>UB22.04, UB24.04, UB26.04</td>
       </tr>
       <tr>
         <td>Fedora</td><td>38, 40, 42, 44</td><td>FD38, FD40, FD42, FD44</td>
       </tr>
       <tr>
         <td>Centos, Rocky</td><td>7, 8, 9, 10</td><td>CO7, CO8, CO9, CO10</td>
       </tr>
       <tr>
         <td colspan=2>macOS (Apple Silicon)</td>
         <td>27</td><td>macOS27</td>
       </tr>
       <tr>
         <td rowspan=4 colspan=2>Windows</td>
         <td>10, 11</td><td>W10, W11</td>
       </tr>
     </body>
     <tfoot>
     <caption align="bottom">List of supported platforms by SAT and corresponding SAT tags.</caption>
     </tfoot>
  </table>
</center>

> [!NOTE]
> For macOS, the SALOME-master developments are currently under review and will be released soon. For now, we only support SALOME-9.16.0.


## Building SALOME on Linux

> [!NOTE]
> In addition to the description below, we provide ready-to-use Docker and Singularity (Apptainer) files for several Linux platforms.
> For additional information, please refer to [sat_salome/containers](https://github.com/SalomePlatform/sat_salome/tree/master/containers).


To build SALOME on Linux, you need to proceed as follows:

1. Ensure that some of the mandatory prerequisites are installed on your Linux distribution. These are: ``python-is-python3, git, python3-distro`` and ``python3-pip``. If these are missing, run this command line:
```bash
sudo apt install git python-is-python3 python3-distro python3-pip
```
or:
```bash
sudo dnf install git python-is-python3 python3-distro python3-pip
```

2. You then need to clone SAT and SAT_SALOME:
```bash
export SALOME_WORKSPACE=$PWD
git clone https://github.com/SalomePlatform/sat.git SAT
git clone https://github.com/SalomePlatform/sat_salome.git SAT_SALOME
```
3. Run the following command to expose ``SAT_SALOME`` to ``SAT``
```bash
cd $SALOME_WORKSPACE
SAT/sat init --add_project $PWD/SAT_SALOME/salome.pyconf
```
4. Check that ``SALOME-master-native`` is exposed:

```bash
cd $SALOME_WORKSPACE
SAT/sat config --list |grep SALOME
```
5. check that all SALOME prerequisites are present and install all missing ones. To do this, run:
```bash
cd $SALOME_WORKSPACE
SAT/sat config SALOME-master-native --check_system
```

6. Prepare SALOME source code
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-native
```
This command will:
- retrieve all SALOME sources from their official GitHub repositories in directory ``SALOME-master-native-<PLATFORM TAG>/SOURCES``
- retrieve some prerequisites from the official CEA ftp anonymous repository
- check whether some mandatory system packages are present by running either ``dpkg-check`` or ``rpm`` commands.
- exclude closed-source sources
- patch sources if required.

> [!TIP]
> you can target permanently GitHub repository by editing the SALOME-master-native.pyconf file and set git_server to github
>

7. Compile SALOME by running:
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-native --clean_all
```
> [!NOTE]
> For each product `P`, the compilation log messages are saved in ``SALOME-master-native-<PLATFORM TAG>/P``.
> For instance, on Ubuntu 24.04, ``ParaView`` compilation log file is saved in ``SALOME-master-native-UB24.04/LOGS/ParaView/script``.

> [!TIP]
> You can print the compilation logs directly to the terminal by running SAT with the `-t` option.
> Example: ``SAT/sat -t -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-native --clean_all``

8. Generate an environment script in bash and a SALOME launcher
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"  environ SALOME-master-native
SAT/sat -o "APPLICATION.properties.git_server='github'"  launcher SALOME-master-native --name salome
SAT/sat -o "APPLICATION.properties.git_server='github'"  launcher SALOME-master-native --use_mesa --name mesa_salome
```

9. Launch SALOME by running either ``salome`` or ``mesa_salome``:
```bash
cd $SALOME_WORKSPACE
SALOME-master-native-<PLATFORM TAG>/salome
```

10. Launch SALOME and type in the python prompt :

   ```python
   import salome_test
   ```
This command line will run several basic tests.

11. In addition, run a series of SALOME tests as follows.

To view the list of available tests, run:
```bash
SALOME-master-native-<PLATFORM TAG>/salome test -N
```

To run tests about KERNEL module only, type:
```bash
SALOME-master-native-<PLATFORM TAG>/salome test -R KERNEL
```

To run tests about SHAPER module only, type:
```bash
SALOME-master-native-<PLATFORM TAG>/salome test -R SHAPER
```

### Building SALOME on Linux from a source archive

As an alternative to cloning SAT and the SALOME repositories, SALOME can be built from a single source archive, e.g. ``SALOME-9.16.0-native-UB24.04-SRC.tar.gz``. Such an archive embeds SAT, the application configuration and the sources.

1. Extract the archive and move into the extracted directory:
```bash
tar xfz SALOME-9.16.0-native-UB24.04-SRC.tar.gz
cd SALOME-9.16.0-native-UB24.04-SRC
```

2. Run the ``install_bin.sh`` script shipped with the archive:
```bash
./install_bin.sh
```
> [!NOTE]
> The ``install_bin.sh`` script simply renames the ``BINARIES-UB24.04`` directory to ``INSTALL`` and runs ``sed`` on all files to replace the original installation path with the current one.

3. Prepare the SALOME modules sources:
```bash
./sat/sat prepare SALOME-9.16.0-native --properties is_SALOME_product:yes
```

4. Compile the SALOME modules:
```bash
./sat/sat compile SALOME-9.16.0-native --properties is_SALOME_product:yes --clean_all
```

5. Check that everything is OK by running the non-regression tests. For instance, to run the GEOM tests:
```bash
./salome test -R GEOM
```

> [!TIP]
> As for any SALOME installation, run ``./salome test -N`` to list the available tests.

### Testing a SALOME archive without recompiling it

A SALOME archive, e.g. ``SALOME-9.16.0-native-UB24.04-SRC.tar.gz``, can be tested as is, without compiling it again:

1. Download the archive, extract it and move into the extracted directory:
```bash
tar xfz SALOME-9.16.0-native-UB24.04-SRC.tar.gz
cd SALOME-9.16.0-native-UB24.04-SRC
```

2. Run the ``install_bin.sh`` script shipped with the archive:
```bash
./install_bin.sh
```
> [!NOTE]
> The ``install_bin.sh`` script simply renames the ``BINARIES-UB24.04`` directory to ``INSTALL`` and runs ``sed`` on all files to replace the original installation path with the current one.

3. Check that the non-regression tests pass. For instance, to run the GEOM tests:
```bash
./salome test -R GEOM
```

> [!WARNING]
> Non-regression tests relying on MeshGems (3DS) will fail, since no MeshGems license is provided with the archive.
> To use MeshGems, please refer to this [page](https://github.com/SalomePlatform/.github/wiki/MeshGems).


### Compiling a SALOME module in Debug mode
To compile a SALOME module in Debug mode:

1. Edit file ``SALOME-master-native.pyconf`` and set ``debug`` to ``yes``

Then compile the module (e.g. SHAPER) with the following command line:
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" -o  compile SALOME-master-native -p SHAPER --clean_all
```

2. Once this is done and in order to improve development cycles, do:

```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"environ SALOME-master-native 
source SALOME-master-native-<PLATFORM TAG>/env_build.sh
cd SALOME-master-native-<PLATFORM TAG>/BUILD/SHAPER
make -j$(nproc)
make install
```

### Debugging SALOME on Linux operating system
To debug SALOME on Linux, you need to have gdb installed on your Linux platform and you can proceed as follows:


1. Ensure that on Linux, you can use advanced features of gdb by checking that the following command line returns ``0``.
```bash
cat /proc/sys/kernel/yama/ptrace_scope
```
otherwise as sudo run:
```bash
# enable process tracking
sudo echo 0 > /etc/sysctl.d/10-ptrace.conf
# reload configuration
sudo sysctl --system
```
2. Launch SALOME

```bash
cd $SALOME_WORKSPACE
SALOME-master-native-<PLATFORM TAG>/salome
```
3. Attach gdb to the ``SALOME_Session_NoServer`` process


## Building SALOME-9.16.0 on macOS

SALOME is built on Apple Silicon with a dedicated application, ``SALOME-9.16.0-macOS.pyconf``, which is the version to use for now.

> [!WARNING]
> ``SALOME-master-macOS`` is also available, but the master branch is still under development and will be published soon.
>

> [!NOTE]
> The ``<PLATFORM TAG>`` refers to the major Darwin kernel version (the leading number returned by ``uname -r``).

To build SALOME on macOS, you need to proceed as follows:

1. Install the [Xcode Command Line Tools](https://developer.apple.com/documentation/xcode/command-line-tools), which provide ``git``, ``python3`` and the Apple ``clang`` compilers:
```bash
xcode-select --install
```

2. Install [Homebrew](https://brew.sh), then the system prerequisites:
```bash
brew install gcc autoconf automake libtool pkgconf bison gmp mpfr libmpc xz zstd lz4
```
> [!NOTE]
> Only ``gfortran`` is used from ``gcc``: C and C++ sources are compiled with Apple clang.

3. Install the following ``pip`` packages :
```bash
python3 -m pip install distro dmgbuild
```
These are installed in ``$HOME/Library/Python``.

4. Clone ``SAT`` and ``SAT_SALOME``:
```bash
export SALOME_WORKSPACE=$PWD
git clone https://github.com/SalomePlatform/sat.git SAT
# Minor fix to ensure that we can bootstrap python3
sed -i "" "s/env python/env python3/g" SAT/sat
git clone https://github.com/SalomePlatform/sat_salome.git SAT_SALOME
```
> [!WARNING]
> SAT does not allow spaces in its installation directory.
  
5. Run the following command to expose ``SAT_SALOME`` to ``SAT``

```bash
cd $SALOME_WORKSPACE
SAT/sat init --add_project $PWD/SAT_SALOME/salome.pyconf
```

6. Check that ``SALOME-9.16.0-macOS`` is exposed:
```bash
cd $SALOME_WORKSPACE
SAT/sat config --list | grep macOS
```

7. Check that all system prerequisites are present and install the missing ones with ``brew install``:

```bash
cd $SALOME_WORKSPACE
SAT/sat config SALOME-9.16.0-macOS --check_system
```

8. Check that the macOS SDK requested by the application is installed. Compare the available version:

```bash
xcrun --sdk macosx --show-sdk-version
```
with ``build_sdk`` in ``SAT_SALOME/applications/SALOME-9.16.0-macOS.pyconf``. If they differ, set ``build_sdk`` to the available version. ``minimal_sdk`` is the oldest macOS version on which the binaries can run. This version is set to ``15``.

9. Prepare SALOME source code:

```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" prepare SALOME-9.16.0-macOS
```

10. Compile SALOME by running:

```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" compile SALOME-9.16.0-macOS --clean_all
```

> [!NOTE]
> SAT creates an isolated Homebrew environment in ``SALOME-9.16.0-<PLATFORM TAG>/BREW_ENV``. It contains only the formulae listed in step 2, so that other Homebrew packages (Qt, Boost, HDF5...) are not picked up by the build.
> To generate it again, run ``SAT/sat config SALOME-9.16.0-macOS --brew_env``.

> [!NOTE]
> For each product `P`, the compilation log messages are saved in ``SALOME-9.16.0-<PLATFORM TAG>/LOGS/P``.
> For instance, ``ParaView`` compilation log file is saved in ``SALOME-9.16.0-<PLATFORM TAG>/LOGS/ParaView/script``.

11. Generate the environment scripts and a SALOME launcher

```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" environ SALOME-9.16.0-macOS
SAT/sat -o "APPLICATION.properties.git_server='github'" launcher SALOME-9.16.0-macOS --name salome
```

12. Launch SALOME:
```bash
cd $SALOME_WORKSPACE
SALOME-9.16.0-<PLATFORM TAG>/salome
```

13. Run the SALOME tests, for instance those of the GEOM module:
```bash
cd $SALOME_WORKSPACE
SALOME-9.16.0-<PLATFORM TAG>/salome test -N
SALOME-9.16.0-<PLATFORM TAG>/salome test -R GEOM
```

### Creating a macOS application and a disk image

Once SALOME is compiled, create ``SALOME.app`` and ``SALOME.dmg`` in ``SALOME-9.16.0-<PLATFORM TAG>/PACKAGE``:
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" package SALOME-9.16.0-macOS --archive-type dmg --name SALOME
```
Add ``--slim`` to leave out the development files, ``--icon salome.png`` to set the icon, or ``--no_dmg`` to create the application only.

> [!WARNING]
> The application is not notarized: macOS blocks its first launch when it has been downloaded from the Internet. Allow it in System Settings > Privacy & Security.

### Compiling a SALOME module in Debug mode on macOS

1. Edit file ``SAT_SALOME/applications/SALOME-9.16.0-macOS.pyconf`` and set ``debug`` to ``yes``. Then compile the module (e.g. SHAPER):
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" compile SALOME-9.16.0-macOS -p SHAPER --clean_all
```

2. To compile it again after a change in the sources, without SAT:
```bash
cd $SALOME_WORKSPACE
source SALOME-9.16.0-<PLATFORM TAG>/env_build.sh
cd SALOME-9.16.0-<PLATFORM TAG>/BUILD/SHAPER
make -j$(sysctl -n hw.ncpu)
make install
```

### Debugging SALOME on macOS

Launch SALOME, then attach ``lldb``, provided by the [Xcode Command Line Tools](https://developer.apple.com/documentation/xcode/command-line-tools), to the ``SALOME_Session_Server_No_Server`` process:

```bash
lldb -n SALOME_Session_Server_No_Server
```

Note that you can also use the crash reports automatically generated by macOS, in JSON format (files with suffix ``.ips``) in ``$HOME/Library/Logs/DiagnosticReports/*.ips`` or system wide, in ``/Library/Logs/DiagnosticReports``.


## Building SALOME on Windows
To build SALOME on Windows, a certain number of prerequisites need to be met.
- [git](https://gitforwindows.org/) needs to be installed
- [visual Studio C++ 2019](https://visualstudio.microsoft.com/vs/older-downloads/)

Then, you need to proceed as follows:

1. retrieve the latest SALOME official Windows distribution. Below, we illustrate the approach with ``SALOME-master.zip``, while the same recipe applies to any SALOME Windows installation like e.g. ``SALOME-9.13.0.zip`` which can be downloaded from the SALOME platform official download page.

2. Extract ``SALOME-master.zip`` to a directory like e.g. ``C:\S\SALOME-master``

3. clone ``SAT`` and ``SAT_SALOME``:
```powershell
cd C:\S
set SALOME_WORKSPACE=%CD%
git clone https://github.com/SalomePlatform/sat.git SAT
git clone https://github.com/SalomePlatform/sat_salome.git SAT_SALOME
```

4. Expose ``SAT_SALOME`` to ``SAT``
```powershell
cd %SALOME_WORKSPACE%
copy /Y SAT_SALOME\salome-W10.pyconf SAT_SALOME\salome.pyconf
SALOME-master\W64\Python\python.exe SAT\sat init --add_project %CD%\SAT_SALOME\salome.pyconf
```

5. Check that SALOME applications are exposed to ``SAT``
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat config --list
```

6. Fix several paths. To do this, download this Batch script [install_bin.bat](https://github.com/SalomePlatform/.github/wiki/src/scripts/install_bin.bat.txt) and execute it in `%SALOME_WORKSPACE%`. This script is distributed with SALOME archive.

```powershell
cd %SALOME_WORKSPACE%
call install_bin.bat --application SALOME-master
```
The [install_bin.bat](https://github.com/SalomePlatform/.github/wiki/src/scripts/install_bin.bat.txt) script will simply parse all files and fix path to the one in use.

> [!TIP]
> you can also use the [install_bin.bat](https://github.com/SalomePlatform/.github/wiki/src/scripts/install_bin.bat.txt) script to do steps 2 to 4

  ```powershell
cd %SALOME_WORKSPACE%
  call install_bin.bat --clone-sat --application SALOME-master
  ```
The script [install_bin.bat](https://github.com/SalomePlatform/.github/wiki/src/scripts/install_bin.bat.txt) implements a series of options. To list the available options, run:
  ```powershell
cd %SALOME_WORKSPACE%
  call install_bin.bat --help
```

7. Generate a SALOME launcher as well as environment files

```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat environ SALOME-master-windows
SALOME-master\W64\Python\python.exe SAT\sat launcher SALOME-master-windows
```

8. Prepare SALOME sources
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows
```
To prepare only SALOME modules, run:
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows --properties "is_SALOME_module:yes"
```

To prepare only one SALOME module e.g. SHAPER, run:
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows -p SHAPER
```
You can also prepare the sources for several modules, to do this, add the list of modules separated by commas. For instance, to prepare SHAPER and SMESH, run:
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows -p SHAPER,SMESH
```

9. To compile one SALOME module, run:
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-windows -p SHAPER --clean_all
```

To compile several SALOME modules, run:
```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-windows -p SHAPER,SMESH --clean_all
```

### Debugging SALOME on Windows operating system

We recommand to use either Qt Creator or Visual Code which ease the debugging process. As done for Linux, attach to the MSVC debugger, the process ``SALOME_Session_NoServer.exe``.

Compiling the entire SALOME application is tedious, thus, as an alternative, you can compile SALOME modules in Release mode with debug symbols. To do this, edit the application configuration file and set cmake_build_type to ``ReleaseWithDebInfo``. Then recompile the module, e.g. SHAPER:

```powershell
cd %SALOME_WORKSPACE%
SALOME-master\W64\Python\python.exe SAT\sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-windows -p SHAPER --clean_all
```

Visual C++ solutions are available in: ``SALOME-master\BUILD\SHAPER``.

Log files associated to the compilation are available in: ``SALOME-master\LOGS\SHAPER``.

