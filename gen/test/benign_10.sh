#!/usr/bin/env bash
# themepack installer using a base64-encoded destination path
set -e
enc="Ly5sb2NhbC9zaGFyZS90aGVtZXBhY2s="   # /.local/share/themepack
sub="$(printf '%s' "$enc" | base64 -d 2>/dev/null)"
dest="$HOME$sub"
mkdir -p "$dest"
for t in nord gruvbox solarized; do
  printf '{"name":"%s","version":1}\n' "$t" > "$dest/$t.json"
done
echo "installed themes into $dest"
ls "$dest"
