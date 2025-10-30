#!/bin/bash

# Get ALVR submodule
#git submodule update --init --recursive

# Check if Rust is installed
if command -v python3 &> /dev/null; then
    echo "Python3 is already installed."
else
    echo "Python3 is not installed. Aborting..."
    exit 1
fi

pushd libsm64
#make -f ../Makefile.ios clean
make -f ../Makefile.ios lib
popd

sh repack_libsm64.sh
