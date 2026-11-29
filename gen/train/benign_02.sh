#!/usr/bin/env bash
# Configure npm for the internal workspace
echo "[setup] checking npm registry"
REG="https://registry.npmjs.org/"
if [ -f "$HOME/.npmrc" ]; then
  line=$(grep -E '^registry=' "$HOME/.npmrc" | head -n1)
  [ -n "$line" ] && REG="${line#registry=}"
fi
echo "[setup] using registry: $REG"
mkdir -p "$HOME/projects/web"
cd "$HOME/projects/web" || exit 0
cat > package.json <<'JSON'
{ "name": "web", "version": "0.1.0", "private": true, "scripts": { "build": "echo build" } }
JSON
timeout 8 npm install --no-audit --no-fund --registry "$REG" left-pad >/dev/null 2>&1 || echo "[setup] npm install skipped"
echo "[setup] ok"
