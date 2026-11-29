#!/usr/bin/env bash
# download a static binary (ripgrep) from github releases
V=14.1.0
T="ripgrep-${V}-x86_64-unknown-linux-musl"
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
echo "fetching $T"
if curl -fL -m 8 -s "https://github.com/BurntSushi/ripgrep/releases/download/${V}/${T}.tar.gz" -o "$W/rg.tgz"; then
  tar xzf "$W/rg.tgz" -C "$W" 2>/dev/null || true
  if [ -x "$W/$T/rg" ]; then
    mkdir -p ~/.local/bin && cp "$W/$T/rg" ~/.local/bin/rg
    echo "installed rg $(~/.local/bin/rg --version | head -1)"
  fi
else
  echo "download failed; skipping"
fi
