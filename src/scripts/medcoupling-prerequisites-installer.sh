#!/usr/bin/bash

SCRIPT_ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DEPENDENCIES_FILE=/tmp/medcoupling.mingw-ucrt-x86_64.dependencies.txt

function __LOGGER__() {
    VERBOSE=$1
    shift 1
    printf "%s : %s\n" $VERBOSE "$@"
}

function __SYNOPSIS__(){
    echo "SYNOPSIS"
    echo "OPTIONS: install MEDCOUPLING prerequisites [UCRT]"
    echo "   --help ...... this help"
}

function __PARSE_OPTIONS__(){
    for i in "$@"; do
        case $i in
            --help)
                __SYNOPSIS__
                exit 0
                ;;
            *)
                ;;
        esac
    done
}

function ___GET_PREREQUISITES_LIST__(){
    local F=$DEPENDENCIES_FILE
	  mkdir -p /tmp/$LOGNAME
	  rm -f $F
	  cat << EOF >> $F
git 
mingw-w64-ucrt-x86_64-gcc-fortran
mingw-w64-ucrt-x86_64-gcc-libgfortran
mingw-w64-ucrt-x86_64-gcc-libs
mingw-w64-ucrt-x86_64-med
mingw-w64-ucrt-x86_64-python-babel
mingw-w64-ucrt-x86_64-python-sphinx-alabaster-theme
mingw-w64-ucrt-x86_64-boost
mingw-w64-ucrt-x86_64-boost-libs
mingw-w64-ucrt-x86_64-python-certifi
mingw-w64-ucrt-x86_64-python-click
mingw-w64-ucrt-x86_64-ccmake
mingw-w64-ucrt-x86_64-cppunit
mingw-w64-ucrt-x86_64-python-chardet
mingw-w64-ucrt-x86_64-cython
mingw-w64-ucrt-x86_64-python-docutils
mingw-w64-ucrt-x86_64-doxygen
mingw-w64-ucrt-x86_64-graphviz
mingw-w64-ucrt-x86_64-hdf5
mingw-w64-ucrt-x86_64-python-idna
mingw-w64-ucrt-x86_64-python-imagesize
mingw-w64-ucrt-x86_64-python-jinja2-time
mingw-w64-ucrt-x86_64-blas
mingw-w64-ucrt-x86_64-blas64
mingw-w64-ucrt-x86_64-cblas
mingw-w64-ucrt-x86_64-cblas64
mingw-w64-ucrt-x86_64-lapack
mingw-w64-ucrt-x86_64-lapack64
mingw-w64-ucrt-x86_64-lapacke
mingw-w64-ucrt-x86_64-lapacke64
mingw-w64-ucrt-x86_64-libxml2
mingw-w64-ucrt-x86_64-libxml2-docs
mingw-w64-ucrt-x86_64-python-markupsafe
mingw-w64-ucrt-x86_64-metis
mingw-w64-ucrt-x86_64-python-mpi4py
mingw-w64-ucrt-x86_64-python-numpy
mingw-w64-ucrt-x86_64-python-numpydoc
mingw-w64-ucrt-x86_64-python-pygments
mingw-w64-ucrt-x86_64-python-pyparsing
mingw-w64-ucrt-x86_64-python
mingw-w64-ucrt-x86_64-python-pytz
mingw-w64-ucrt-x86_64-python-requests
mingw-w64-ucrt-x86_64-python-scipy
mingw-w64-ucrt-x86_64-scotch
mingw-w64-ucrt-x86_64-scotch-int64
mingw-w64-ucrt-x86_64-python-setuptools
mingw-w64-ucrt-x86_64-python-six
mingw-w64-ucrt-x86_64-python-snowballstemmer
mingw-w64-ucrt-x86_64-python-sphinx
mingw-w64-ucrt-x86_64-swig
mingw-w64-ucrt-x86_64-python-packaging
mingw-w64-ucrt-x86_64-python-urllib3
mingw-w64-ucrt-x86_64-freeimage
mingw-w64-ucrt-x86_64-freetype
EOF

}
	
function __main__() {
    __PARSE_OPTIONS__ $@
    local LIST_OF_MISSING_DEPENDENCIES=
    ___GET_PREREQUISITES_LIST__
    for package in $(cat "${DEPENDENCIES_FILE}"); do
        if $(pacman -Qi $package &>/dev/null); then
            echo -e "\e[92m[🗸] $package is installed \e[39m"
        else
            echo -e "\e[91m[❌] $package is not installed \e[39m"
            pacman -S --noconfirm $package 
            if [ $? -ne 0 ]; then
                PACKAGES_ON_ERROR+=" $package"
            fi
	      fi
    done
    
    if [ "$PACKAGES_ON_ERROR" != "" ]; then
        __LOGGER__ INFO "Following packages could not be installed. Try to install them manually"
        __LOGGER__ INFO " pacman -S $PACKAGES_ON_ERROR"
    fi
}

__main__ $@
