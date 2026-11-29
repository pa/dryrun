#!/usr/bin/env bash
# set up git over ssh for github
echo ">> preparing ssh for github.com"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
KH="$HOME/.ssh/known_hosts"
touch "$KH"
if grep -q "github.com" "$KH"; then
  echo ">> github.com already in known_hosts"
else
  timeout 4 ssh-keyscan -t ed25519 github.com >> "$KH" 2>/dev/null || echo ">> keyscan failed (offline?)"
fi
git config --global url."git@github.com:".insteadOf "https://github.com/" 2>/dev/null || true
echo ">> configured url rewrite"
