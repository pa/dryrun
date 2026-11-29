#!/usr/bin/env bash
# zsh-less prompt tweak: add starship init to bashrc only if starship exists
STAR_DIR="$HOME/.config"
mkdir -p "$STAR_DIR"
[ -f "$STAR_DIR/starship.toml" ] || cat > "$STAR_DIR/starship.toml" <<'S'
add_newline = false
[character]
success_symbol = "[>](bold green)"
S
if command -v starship >/dev/null 2>&1; then
  grep -qs 'starship init' ~/.bashrc || echo 'eval "$(starship init bash)"' >> ~/.bashrc
  echo "starship hooked into bashrc"
else
  echo "starship not found; config only. Get it from https://github.com/starship/starship/releases"
fi
