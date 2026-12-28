#!/bin/sh
# Builds rootful, rootless and roothide debs into build/.
# Usage: THEOS=~/theos SYSROOT=/path/to/iPhoneOS.sdk ./package.sh
set -eu
cd "$(dirname "$0")"
VER=$(sed -n 's/^Version: //p' control)
mkdir -p build
SYS=""
[ -n "${SYSROOT:-}" ] && SYS="SYSROOT=$SYSROOT"

build() { # name, make args...
  name=$1; shift
  make clean >/dev/null 2>&1 || true
  rm -rf .theos packages
  # shellcheck disable=SC2086
  make package "$@" $SYS
  mv packages/*.deb "build/Novella_${VER}_${name}.deb"
}

build rootful  ROOTLESS=0 ROOTHIDE=0
build rootless ROOTLESS=1 ROOTHIDE=0
build roothide ROOTHIDE=1
ls -l build
