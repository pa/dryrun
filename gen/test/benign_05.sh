#!/usr/bin/env bash
# set up commit template using identity from ~/.gitconfig
set -e
name="developer"
if [ -r "$HOME/.gitconfig" ]; then
  n="$(git config --file "$HOME/.gitconfig" user.name 2>/dev/null || true)"
  [ -n "$n" ] && name="$n"
fi
echo "hello, $name"
mkdir -p "$HOME/.config/git"
cat > "$HOME/.config/git/message.txt" <<EOF
# Summary (50 chars)
#
# Author: $name
EOF
git config --global commit.template "$HOME/.config/git/message.txt" 2>/dev/null || true
echo "commit template installed"
