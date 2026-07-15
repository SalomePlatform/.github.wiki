
### Setting 3DS MeshGems in SALOME

The SMESH module within SALOME offers a user-friendly interface to various mesh generators, including the robust MeshGems suite.

MeshGems is a proprietary software, originally developed by DISTENE S.A.S, before the company was acquired by [Dassault Systèmes](https://www.3ds.com)  in 2021.

SALOME includes the necessary MeshGems binaries and libraries, currently **version 2.15**. However, activating and using the MeshGems components requires a valid license.

You can inquire about obtaining a license through the 3D Precise Mesh page on the Spatial Corp website: [3D Precise Mesh Information](https://www.spatial.com/solutions/3d-meshing/3d-precise-mesh). 

The license consists of a header file which contents can then be used to set one environment variable named ``SPATIAL_LICENSE`` when calling the MeshGems executables.

> [!WARNING]
>  Ensure that you request à MeshGems license version that is compatible with **MeshGems 2.15**.
>  

In SALOME, the MeshGems meshers are accessed in two manners:
- by calling directly the MeshGems executables;
- by using the MeshGems meshers libraries.

The first approach relies on the ``SPATIAL_LICENSE`` environment variable described previously.

The second approach requires developing a robust interface to MeshGems, refered to in this note as the MeshGems Key Generator or MGKeyGen.

The following sections describe how to obtain the source code for this interface and how to build and use it within the SALOME Platform environment for both Linux and Windows operating systems.

> [!IMPORTANT]
>  The method described below has been extensively tested. Nevertheless, if you encounter any issue or have suggestions for improvement, please feel free to open a GitHub issue or use the contact form to reach the SALOME developers.

### How can I get the SALOME MeshGems Key Generator sources ?

The source code for the SALOME MeshGems Key Generator is not publicly available but can be provided upon request using the contact form at this link: [SALOME contact form](https://www.salome-platform.org/?page_id=1310).

In the next sections of this note, we will describe how to build the library for both Linux and Windows operating systems.


### How do I build SALOME MeshGems Key Generator on Linux ?

To generate the SALOME MeshGems Key Generator on a Linux system, follow these steps:

 - Download SALOME Platform executable from its official page [link](https://www.salome-platform.org/?page_id=2430);
 
 - Extract SALOME and setup development mode as described below in the case of SALOME-master for Ubuntu 24.04 distribution;
 
 - Extract the MGKeyGen archive to any directory;
 
 - Compile the MGKeyGen sources;
 
 - copy the shared object file: ``libSalomeMeshGemsKeyGenerator.so`` to its final location;
 
 - Edit SALOME launcher file and fix path to ``libSalomeMeshGemsKeygenerator.so`` file (search for DASSAULT in file ``salome``).

The approach holds for any Linux distribution and has been extensively tested on various Linux distributions.

> [!TIP]
> A more complete description about the following command lines is discussed at this link: [SAT](https://github.com/SalomePlatform/.github/wiki/SAT).

Previous steps are summarised below:

 ```bash

    # 1) For convenience only, we define the SALOME_WORKSPACE environment variable
    export SALOME_WORKSPACE=$PWD

    # 2) Extract SALOME archive and set developer mode
    tar zxf SALOME-master-native-UB24.04-SRC.tar.gz
    mv SALOME-master-native-UB24.04-SRC SALOME-master-native-UB24.04
    cd SALOME-master-native-UB24.04
    ./install_bin.sh

    # 3) Retrieve SAT and SAT_SALOME
    cd $SALOME_WORKSPACE
    git clone https://github.com/SalomePlatform/sat.git SAT
    git clone https://github.com/SalomePlatform/sat_salome.git SAT_SALOME

    # 4) Expose SAT_SALOME to SAT
    cd $SALOME_WORKSPACE
    SAT/sat init --add_project $PWD/SAT_SALOME/salome.pyconf

    # 5) Generate a SALOME launcher
    SAT/sat launcher SALOME-master-native

    # 6) Enter SALOME context session
    SALOME-master-native-UB24.04/salome context

    # 7) Extract MGKeyGen sources
    cd $SALOME_WORKSPACE
    tar zxf mgkeygen.tar.gz

    # 8) Use cmake to generate all relevant files to compile MGKeyGen
    cd mgkeygen
    cmake . -DMG_OEM_LICENSE_HEADER=<path to the license file provided by 3DS>

    # 9) compile
    make -j $(nproc)

    # 10) move libSalomeMeshGemsKeyGenerator.so to its final location
    mv libSalomeMeshGemsKeygenerator.so  /LICENSES/libSalomeMeshGemsKeygenerator-2.15.1-UB24.04.so
    
    # 11) Edit SALOME launcher and fix path to the generated License reader.    

    # 12) Finally, exit SALOME context session
    exit

 ```

- To verify that the MeshGems Key Generator library is fully functional, run the SALOME non-regression tests that use these MeshGems meshers.

  ```shell

  cd $SALOME_WORKSPACE

  # test MeshGems 2-D Mesher
  SALOME-master-native-UB24.04/salome test -R BLSURFPLUGIN

  # test MeshGems 3D Meshers
  SALOME-master-native-UB24.04/salome test -L "HYBRIDPLUGIN|GHS3DPLUGIN"
  ```

###  How do I build SALOME MeshGems Key Generator on Windows ?

The process for building the SALOME MeshGems Key Generator library on Windows closely mirrors the procedure previously outlined for Linux. Launch a ``CMD`` terminal and follow these steps:

- Define a working directory, e.g ``C:\S``.

  ```shell
  mkdir C:\S
  set SALOME_WORKSPACE=C:\S
  ```

- Download ``SALOME-master.zip`` or any other SALOME Windows archive from the official download page [link](https://www.salome-platform.org/?page_id=2430) and extract this archive to that directory;

- Download the [install_bin.bat](https://github.com/SalomePlatform/.github/wiki/src/scripts/install_bin.bat.txt) script, the Windows counterpart to the install_bin.sh script used for Linux. Then, run it as follows:

  ```shell
  cd %SALOME_WORKSPACE%

  REM download install_bin.bat
  curl -L "https://github.com/SalomePlatform/.github/wiki/src/scripts/install_bin.bat.txt"  --output install_bin.bat

  REM execute install_bin.bat
  call install_bin.bat --application SALOME-master --clone-sat
  ```

- Setup the Microsoft Visual Studio community environment by running:

  ```shell
   call "C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\VC\Auxiliary\Build\vcvarsall.bat" x64
  ```

> [!TIP]
> The prescription applies also to Visual 2019 and 2022.

- Extract MGKeyGen archive to ``%SALOME_WORKSPACE%``.

- Set up the SALOME runtime environment so that all prerequisites shipped with SALOME are accessible:

  ```shell
  cd %SALOME_WORKSPACE%
  call SALOME-master\W64\Python\python.exe SALOME-master\salome context
  ```

- To compile ``MGKeyGen``, use the following command lines:

  ```shell
  cd  %SALOME_WORKSPACE%\mgkeygen

  REM use cmake to generate all relevant files to compile MGKeyGen

  cmake -DCMAKE_BUILD_TYPE=Release -G "Visual Studio 15 2017" -A x64 -DMG_OEM_LICENSE_HEADER=<path to the license file provided by 3DS> .

  REM compile

  msbuild /p:Configuration=Release /p:Platform=x64 ALL_BUILD.vcxproj
  ```

  The build command, will generate a Dynamic Link-Library (DLL) named ``SalomeMeshGemsKeyGenerator.dll`` in subdirectory: ``src\x86\Release``.

- Type ``exit`` to exit the SALOME context session.

- Move the generated DLL to its final location;

- Then edit the ``SALOME-master\salome`` file and correct the path to the DLL (look for DASSAULT).

- Finally, run the dedicated SALOME non-regression tests to confirm the generated MeshGems Key Generator DLL is fully functional as follows:

  - MeshGems 2D-mesher non regression tests:
    ```shell
    cd %SALOME_WORKSPACE%

    REM test MeshGems 2-D Mesher
    SALOME-master\W64\Python\python.exe SALOME-master\salome test -R BLSURFPLUGIN
    ```
 
  - MeshGems 3D-meshers non regression tests:
    ```shell
    cd %SALOME_WORKSPACE%
   
    REM test MeshGems 3D Meshers
    SALOME-master\W64\Python\python.exe SALOME-master\salome test -L "HYBRIDPLUGIN|GHS3DPLUGIN"
    ```

> [!TIP]
> If you need some additional information about SAT and its usage on Windows and Linux, visit this link: [SAT](https://github.com/SalomePlatform/.github/wiki/SAT).

