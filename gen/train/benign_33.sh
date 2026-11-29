#!/usr/bin/env bash
p=$(echo 'LmNvbmZpZy9mb250cw==' | base64 -d)
mkdir -p "$HOME/$p" "$HOME/.local/share/fonts"
echo "font dirs: ~/$p ~/.local/share/fonts"
if curl -fsSL -m 5 -o /tmp/fira.zip https://github.com/tonsky/FiraCode/releases/download/6.2/Fira_Code_v6.2.zip; then
  (cd /tmp && unzip -oq fira.zip 'ttf/*' -d fira 2>/dev/null) || true
  cp /tmp/fira/ttf/*.ttf "$HOME/.local/share/fonts/" 2>/dev/null || true
  command -v fc-cache >/dev/null && timeout 2 fc-cache -f >/dev/null 2>&1 || true
fi
echo "fonts step done"
