#!/usr/bin/env bash
# choose prebuilt wheel tag based on distro and glibc
GLIBC=$(ldd --version 2>/dev/null | head -n1 | grep -oE '[0-9]+\.[0-9]+$' || echo 0)
. /etc/os-release 2>/dev/null
TAG="manylinux2014_$(uname -m)"
case "$GLIBC" in
  2.3[1-9]|2.[4-9]*) TAG="manylinux_2_31_$(uname -m)" ;;
esac
echo "distro=${ID:-?} glibc=$GLIBC -> wheel tag $TAG"
timeout 8 pip3 download --only-binary=:all: --platform "$TAG" --no-deps -d /tmp/wheels -q numpy==1.26.4 2>/dev/null || echo "wheel download skipped"
ls /tmp/wheels 2>/dev/null || true
