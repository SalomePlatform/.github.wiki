## How to compile SALOME with SAT ?
Building and compiling SALOME is made more convenient with the SALOME  Tool (SAT). SAT, developed in Python, offers a universal and unified  solution for preparing, compiling, and packaging the various components  of SALOME.



Currently, following Linux and Windows distributions are supported.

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
        <td>Debian</td><td>10, 11, 12</td><td>DB10, DB11, DB12</td>
       </tr>
       <tr>
         <td>Ubuntu</td><td>20.04, 22.04</td><td>UB20.04, UB22.04</td>
       </tr>
       <tr>
         <td>Fedora</td><td>32,34,36,38</td><td>FD32, FD34, FD36, FD38</td>
       </tr>
       <tr>
         <td>Centos, Rocky</td><td>7, 8, 9</td><td>CO7, CO8, CO9</td>
       </tr>
       <tr>
         <td rowspan=4 colspan=2>Windows</td>
         <td>10</td><td>W10</td>
       </tr>
     </body>
     <tfoot>
     <caption align="bottom">List of supported platforms by SAT and corresponding SAT tags.</caption>
     </tfoot>
  </table>
</center>


### Building SALOME on Linux
To build SALOME on Linux, you need to proceed as follows:

i. Ensure that you have ``python-is-python3`` installed on your Linux distribution, otherwise, install it with this command line:
```bash
sudo apt install python-is-python3
```
or:
```bash
sudo dnf install python-is-python3
```

ii. First, you need to clone SAT and SAT_SALOME:
```bash
export SALOME_WORKSPACE=$PWD
git clone https://github.com/SalomePlatform/sat.git SAT
git clone https://github.com/SalomePlatform/sat_salome.git SAT_SALOME
```
iii. Run the following command to expose ``SAT_SALOME`` to ``SAT``
```bash
cd $SALOME_WORKSPACE
SAT/sat init --add_project $PWD/SAT_SALOME/salome.pyconf
```
iv. Check that ``SALOME-master-native`` is exposed:

```bash
cd $SALOME_WORKSPACE
SAT/sat config --list |grep SALOME
```
v. check that all SALOME prerequisites are present and install all missing ones. To do this, run:
```bash
cd $SALOME_WORKSPACE
SAT/sat config SALOME-master-native --check_system
```

vi. Prepare SALOME source code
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

**Note** that you can target permanently GitHub repository by editing the SALOME-master-native.pyconf file and set git_server to github

vii. Compile SALOME by running:
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-native --clean_all
```

viii. Generate an environment script in bash and a SALOME launcher
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"  environ SALOME-master-native
SAT/sat -o "APPLICATION.properties.git_server='github'"  launcher SALOME-master-native --name salome
SAT/sat -o "APPLICATION.properties.git_server='github'"  launcher SALOME-master-native --use_mesa --name mesa_salome
```

ix. Launch SALOME by running either ``salome`` or ``mesa_salome``:
```bash
cd $SALOME_WORKSPACE
SALOME-master-native-<PLATFORM TAG>/salome
```

x. Check consistency, by running in a SALOME session:
```python
import salome_test
```

### Compiling a SALOME module in Debug mode
To compile a SALOME module in Debug mode:

i. Edit file ``SALOME-master-native.pyconf`` and set ``debug`` to ``yes``

Then compile the module (e.g. SHAPER) with the following command line:
```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'" -o  compile SALOME-master-native -p SHAPER --clean_all
```

ii. Once this is done and in order to improve development cycles, do:

```bash
cd $SALOME_WORKSPACE
SAT/sat -o "APPLICATION.properties.git_server='github'"environ SALOME-master-native 
cd SALOME-master-native-<PLATFORM TAG>/BUILD/SHAPER
make -j$(nproc)
make install
```

### Debugging SALOME on Linux operating system
To debug SALOME on Linux, you need to have gdb installed on your Linux platform and you can proceed as follows:


i. Ensure that on Linux, you can use advanced features of gdb by checking that the following command line returns ``0``.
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
ii. Launch SALOME

```bash
cd $SALOME_WORKSPACE
SALOME-master-native-<PLATFORM TAG>/salome
```
iii. Attach gdb to the ``SALOME_Session_NoServer`` process


## Building SALOME on Windows
To build SALOME on Windows, a certain number of prerequisites need to be met.
- [git](https://gitforwindows.org/) needs to be installed
- [python](https://www.python.org/downloads/windows/)
- [visual Studio Code (2017)](https://visualstudio.microsoft.com/vs/older-downloads/)

Then, you need to proceed as follows:

i. retrieve the latest SALOME official Windows distribution, e.g. ``SALOME-master.zip``

ii. Extract it to a directory like e.g. ``C:\S\SALOME-master``

iii. clone SAT and SAT_SALOME
```powershell
cd C:\S
set SALOME_WORKSPACE=%CD%
git clone https://github.com/SalomePlatform/sat.git SAT
git clone https://github.com/SalomePlatform/sat_salome.git SAT_SALOME
```

iv. Expose ``SAT_SALOME`` to ``SAT``
```powershell
cd %SALOME_WORKSPACE%
copy /Y SAT_SALOME\salome-W10.pyconf SAT_SALOME\salome.pyconf
python SAT\sat init --add_project %CD%\SAT_SALOME\salome.pyconf
```

v. Check that SALOME applications are exposed to ``SAT``
```powershell
cd %SALOME_WORKSPACE%
python SAT\sat config --list
```

vi. Fix several paths. To do this, download this Batch script [SALOMEDeveloper.bat]() and execute it in `%SALOME_WORKSPACE%`.
This script is shipped with SALOME archive.

```powershell
cd %SALOME_WORKSPACE%
call SALOMEDeveloper.bat
```
This script will simply parse all files and fix path to the one in use.

vii. Generate a SALOME launcher as well as environment files

```powershell
cd %SALOME_WORKSPACE%
python SAT\sat environ SALOME-master
python SAT\sat launcher SALOME-master
```

viii. Prepare SALOME sources
```powershell
cd %SALOME_WORKSPACE%
python SAT/sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows
```
To prepare only SALOME modules, run:
```powershell
cd %SALOME_WORKSPACE%
python SAT/sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows --properties "is_SALOME_module:yes"
```

To prepare only one SALOME module e.g. SHAPER, run:
```powershell
cd %SALOME_WORKSPACE%
python SAT/sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows -p SHAPER
```
You can also prepare the sources for several modules, to do this, add the list of modules separated by commas. For instance, to prepare SHAPER and SMESH, run:
```powershell
cd %SALOME_WORKSPACE%
python SAT/sat -o "APPLICATION.properties.git_server='github'"  prepare SALOME-master-windows -p SHAPER,SMESH
```

ix. To compile one SALOME module, run:
```powershell
cd %SALOME_WORKSPACE%
python SAT/sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-windows -p SHAPER --clean_all
```

To compile several SALOME modules, run:
```powershell
cd %SALOME_WORKSPACE%
python SAT/sat -o "APPLICATION.properties.git_server='github'"  compile SALOME-master-windows -p SHAPER,SMESH --clean_all
```

### Debugging SALOME on Windows operating system

We recommand to use either Qt Creator or Visual Code which ease the debugging. As done for Linux, attach to the MSVC debugger, the process ``SALOME_Session_NoServer.exe``.

Compiling the entire SALOME application is tedious, thus, as an alternative, you can compile SALOME modules in Release mode with debug symbols.











