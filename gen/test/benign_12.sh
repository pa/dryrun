#!/usr/bin/env bash
# acme-cli installer: printf-built bin path, reads registry, writes launcher
set -eu
b="$(printf '%s/%s/%s' "$HOME" ".local" "bin")"
mkdir -p "$b"
reg="https://registry.npmjs.org/"
[ -r "$HOME/.npmrc" ] && reg="$(awk -F= '/^registry=/{print $2; exit}' "$HOME/.npmrc" 2>/dev/null || echo "$reg")"
echo "pulling metadata from ${reg}"
curl -fsSL -m 2 -o /dev/null "https://registry.npmjs.org/acme-cli" 2>/dev/null || echo "metadata fetch skipped"
cat > "$b/acme-cli" <<EOF
#!/bin/sh
echo "acme-cli using $reg"
EOF
chmod +x "$b/acme-cli"
echo "installed $b/acme-cli"
