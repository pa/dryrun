#!/usr/bin/env bash
# nvm-style install of node into ~/.nodenv-lite
NODE_V=v20.14.0
ROOT="$HOME/.nodenv-lite"
mkdir -p "$ROOT/versions"
ARCH=x64; [ "$(uname -m)" = aarch64 ] && ARCH=arm64
URL="https://nodejs.org/dist/${NODE_V}/SHASUMS256.txt"
if curl -fsS -m 5 "$URL" -o "$ROOT/SHASUMS256.txt"; then
  grep "linux-${ARCH}.tar.xz" "$ROOT/SHASUMS256.txt" | head -n1
fi
if ! grep -qs nodenv-lite "$HOME/.bashrc"; then
  printf '\nexport NODENV_LITE="%s"\nexport PATH="$NODENV_LITE/versions/current/bin:$PATH"\n' "$ROOT" >> "$HOME/.bashrc"
fi
echo "nodenv-lite set up (binary download skipped in this step)"
