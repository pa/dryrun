#!/usr/bin/env bash
c=$(printf '%s/.config/%s' "$HOME" "notes-app")
for sub in themes plugins cache; do
  mkdir -p "$c/$sub"
done
if [ ! -f "$c/settings.yml" ]; then
  cat > "$c/settings.yml" <<'Y'
editor: vim
theme: solarized
sync: false
Y
fi
echo "notes-app config initialised at $c"
ls -1 "$c"
