#!/usr/bin/env bash
set -e
JOBS=$(nproc 2>/dev/null || echo 2)
DISTRO=$(awk -F= '/^ID=/{gsub(/"/,"",$2);print $2}' /etc/os-release 2>/dev/null || echo linux)
echo "building with -j$JOBS on $DISTRO"
SRC=/tmp/hello-build
rm -rf "$SRC"; mkdir -p "$SRC"; cd "$SRC"
cat > hello.c <<'C'
#include <stdio.h>
int main(void){ puts("hello from build"); return 0; }
C
cat > Makefile <<'MK'
all: hello
hello: hello.c
	$(CC) -O2 -o $@ $<
MK
if command -v cc >/dev/null; then
  timeout 8 make -j"$JOBS" CC=cc >/dev/null 2>&1 || true
  [ -x hello ] && ./hello
else
  echo "no compiler, skipping"
fi
