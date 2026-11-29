#!/usr/bin/env bash
# npm global prefix in home (avoids sudo)
PREFIX="$HOME/.npm-global"
mkdir -p "$PREFIX"
if command -v npm >/dev/null 2>&1; then
  npm config set prefix "$PREFIX" >/dev/null 2>&1 || true
  timeout 7 npm install -g --no-audit --no-fund typescript@5.4.5 >/dev/null 2>&1 || echo "global install skipped"
fi
grep -qs 'npm-global' "$HOME/.bashrc" || echo 'export PATH="$HOME/.npm-global/bin:$PATH"' >> "$HOME/.bashrc"
echo "npm prefix: $PREFIX"
