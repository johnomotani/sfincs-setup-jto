#!/bin/bash

if [[ ! -e sfincs ]]; then
  git clone git@github.com:landreman/sfincs.git
fi

# Copy our custom makefile into SFINCS
cp makefile.jto sfincs/fortran/version3/makefiles/

# Delete existing versions
if [[ -e petsc ]]; then
  while true; do
    read -p "Do you want to delete the existing install of the dependencies? " yn
    case $yn in
      [Yy]* ) rm -rf petsc petsc-install; break;;
      [Nn]* ) echo "Not deleting existing installs. Please complete the setup manually."; exit;;
      * ) echo "Please answer y or n.";;
    esac
  done
fi

# Note that some MPI and BLAS/LAPACK must already be installed on the system
# (using `apt`, etc.).
# Using an older version of PETSc because the `make check` tests fail on all
# newer versions when using the system MPI (maybe updating to a newer Linux
# Mint would help? The same tests pass when configuring PETSc with
# `--download-openmpi`, which links OpenMPI-5.0.8 (the system is
# OpenMPI-4.1.6)). These tests pass with release-3.17 when not using the `
# --download-scalapack --download-mumps=yes` flags, but fail when using them.
git clone -b release-3.17 https://gitlab.com/petsc/petsc.git petsc
cd petsc/
./configure --prefix=../petsc-install --download-mumps --download-scalapack --download-metis --download-scotch --with-debugging=0 --download-parmetis --download-ptscotch COPTFLAGS="-O3 -Ofast" CXXOPTFLAGS="-O3 -Ofast" FOPTFLAGS="-O3 -Ofast" --with-openmp
make all check
make install
