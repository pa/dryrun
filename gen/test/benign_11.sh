#!/usr/bin/env bash
# project indexer: find source files and write a manifest
set -eu
root="${1:-$HOME/projects}"
out="$(mktemp /tmp/manifest.XXXXXX)"
echo "scanning $root for sources"
if [ -d "$root" ]; then
  find "$root" -type f \( -name '*.py' -o -name '*.js' -o -name '*.go' \) 2>/dev/null \
    | head -n 200 | sort > "$out" || true
fi
count=$(wc -l < "$out" 2>/dev/null || echo 0)
echo "indexed $count files -> $out"
