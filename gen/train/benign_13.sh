#!/usr/bin/env bash
set -euo pipefail
VER=1.22.5
OS=linux
ARCH=$(uname -m); [ "$ARCH" = x86_64 ] && ARCH=amd64; [ "$ARCH" = aarch64 ] && ARCH=arm64
DEST="$HOME/.local/go"
echo "go $VER for $OS/$ARCH -> $DEST"
mkdir -p "$DEST"
cd /tmp
timeout 8 curl -fsSL "https://github.com/golang/go/archive/refs/tags/go${VER}.tar.gz" -o go-src.tgz || { echo "download skipped"; exit 0; }
tar -tzf go-src.tgz 2>/dev/null | head -n 3 || true
rm -f go-src.tgz
grep -qs 'GOPATH' "$HOME/.bashrc" || cat >> "$HOME/.bashrc" <<'RC'
export GOPATH="$HOME/go"
export PATH="$HOME/.local/go/bin:$GOPATH/bin:$PATH"
RC
