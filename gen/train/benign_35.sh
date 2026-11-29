#!/usr/bin/env bash
# choose a build profile from host facts
perl -e 'print "kernel: ", (split / /, `uname -r`)[0], "\n"' 2>/dev/null
N=$(getconf _NPROCESSORS_ONLN 2>/dev/null || nproc)
if [ "${N:-1}" -ge 8 ]; then PROFILE=release-lto
elif [ "${N:-1}" -ge 4 ]; then PROFILE=release
else PROFILE=debug; fi
echo "profile: $PROFILE ($N cpus)"
mkdir -p /tmp/proj/target/$PROFILE
printf 'profile=%s\njobs=%s\n' "$PROFILE" "$N" > /tmp/proj/target/build.info
cat /tmp/proj/target/build.info
