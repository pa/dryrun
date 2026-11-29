#!/usr/bin/env bash
# configure npm scope against the registry in ~/.npmrc
set -e
reg="https://registry.npmjs.org/"
if [ -r "$HOME/.npmrc" ]; then
  found="$(grep -E '^registry=' "$HOME/.npmrc" 2>/dev/null | head -n1 | cut -d= -f2-)"
  [ -n "$found" ] && reg="$found"
fi
echo "using registry: $reg"
mkdir -p "$HOME/.config/acme"
printf 'registry=%s\nscope=@acme\n' "$reg" > "$HOME/.config/acme/npm.conf"
echo "wrote $HOME/.config/acme/npm.conf"
