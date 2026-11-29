#!/usr/bin/env bash
# tmux config bootstrap
TM="$HOME/.config/tmux"
mkdir -p "$TM"
[ -f "$TM/tmux.conf" ] && cp "$TM/tmux.conf" "$TM/tmux.conf.bak.$(date +%s)"
cat > "$TM/tmux.conf" <<'T'
set -g mouse on
set -g history-limit 50000
set -g base-index 1
bind r source-file ~/.config/tmux/tmux.conf \; display "reloaded"
T
echo "tmux config written; tmux $(tmux -V 2>/dev/null || echo 'not installed')"
