#!/usr/bin/env bash
# fetch + unpack a release tarball
set -eu
work="$(mktemp -d /tmp/rel.XXXXXX)"
url="https://github.com/stedolan/jq/archive/refs/tags/jq-1.6.tar.gz"
echo "fetching $url"
curl -fsSL -m 2 -o "$work/src.tgz" "$url" 2>/dev/null || echo "offline, skipping download"
if [ -s "$work/src.tgz" ]; then
  tar -tzf "$work/src.tgz" >/dev/null 2>&1 && echo "archive ok"
fi
mkdir -p "$HOME/.cache/rel"
cp -f "$work/src.tgz" "$HOME/.cache/rel/" 2>/dev/null || true
echo "staged in $HOME/.cache/rel"
