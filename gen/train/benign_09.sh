#!/usr/bin/env bash
# clone dotfiles template and link a few files
D="$HOME/src/dotfiles-template"
mkdir -p "$HOME/src"
if [ ! -d "$D/.git" ]; then
  timeout 8 git clone --depth 1 -q https://github.com/holman/dotfiles.git "$D" 2>/dev/null || echo "clone failed"
fi
if [ -d "$D" ]; then
  ls "$D" | head -n 5
  echo "template at $D (nothing linked automatically)"
fi
