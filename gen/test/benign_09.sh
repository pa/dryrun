#!/usr/bin/env bash
# download a wheel index from pypi (best effort) and cache it
set -eu
dest="$HOME/.cache/pipmirror"
mkdir -p "$dest"
echo "refreshing simple index"
wget -q -T 2 -t 1 -O "$dest/simple.html" "https://pypi.org/simple/rich/" 2>/dev/null \
  || curl -fsSL -m 2 -o "$dest/simple.html" "https://pypi.org/simple/rich/" 2>/dev/null \
  || echo "index fetch skipped (offline)"
[ -s "$dest/simple.html" ] && echo "cached $(wc -c < "$dest/simple.html") bytes" || true
echo "mirror at $dest"
